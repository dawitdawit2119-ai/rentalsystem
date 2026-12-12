import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  Logger,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../../common/prisma/prisma.service';
import { ChapaAdapter } from './adapters/chapa.adapter';
import { TelebirrAdapter } from './adapters/telebirr.adapter';
import { InitiateEscrowDto, ConfirmHandoverDto, EscrowCalculationResultDto } from './dto/payment.dto';
import {
  ContractStatus,
  EscrowStatus,
  PaymentProvider,
  TransactionType,
} from '@prisma/client';
import { PROCLAMATION_1320_2024 } from '../../common/constants/proclamation.constants';

@Injectable()
export class EscrowPaymentService {
  private readonly logger = new Logger(EscrowPaymentService.name);
  private readonly platformFeePercent: number;

  constructor(
    private readonly prisma: PrismaService,
    private readonly configService: ConfigService,
    private readonly chapaAdapter: ChapaAdapter,
    private readonly telebirrAdapter: TelebirrAdapter,
  ) {
    const configuredFee = parseFloat(
      this.configService.get<string>('ESCROW_PLATFORM_FEE_PERCENT', '2.5'),
    );
    // Enforce Proclamation limits between 2.0% and 3.0%
    this.platformFeePercent = Math.min(
      Math.max(configuredFee, PROCLAMATION_1320_2024.ESCROW_PLATFORM_FEE_MIN_PERCENT),
      PROCLAMATION_1320_2024.ESCROW_PLATFORM_FEE_MAX_PERCENT,
    );
  }

  /**
   * Calculates the escrow breakdown compliant with Proclamation 1320/2024
   */
  async calculateEscrowBreakdown(contractId: string): Promise<EscrowCalculationResultDto> {
    const contract = await this.prisma.contract.findUnique({
      where: { id: contractId },
    });

    if (!contract) {
      throw new NotFoundException(`Rental contract ${contractId} not found`);
    }

    const monthlyRent = contract.rentAmount;
    // Statutory check: deposit cannot exceed 2 months rent
    const maxAllowedDeposit = monthlyRent * PROCLAMATION_1320_2024.MAX_SECURITY_DEPOSIT_MONTHS;
    const securityDeposit = Math.min(contract.securityDeposit, maxAllowedDeposit);

    const platformFeeAmount = parseFloat(
      ((monthlyRent * this.platformFeePercent) / 100).toFixed(2),
    );
    const totalPayableAmount = parseFloat(
      (monthlyRent + securityDeposit + platformFeeAmount).toFixed(2),
    );

    return {
      monthlyRent,
      securityDeposit,
      platformFeePercent: this.platformFeePercent,
      platformFeeAmount,
      totalPayableAmount,
      currency: contract.currency || PROCLAMATION_1320_2024.DEFAULT_CURRENCY,
    };
  }

  /**
   * Initiates payment of 1st month rent + deposit + platform fee into escrow
   */
  async initiateEscrowDeposit(userId: string, dto: InitiateEscrowDto) {
    const contract = await this.prisma.contract.findUnique({
      where: { id: dto.contractId },
      include: {
        tenant: true,
        landlord: true,
        property: true,
      },
    });

    if (!contract) {
      throw new NotFoundException(`Rental contract ${dto.contractId} not found`);
    }

    if (contract.tenantId !== userId) {
      throw new ForbiddenException('Only the designated tenant of this contract can fund the escrow account');
    }

    if (contract.status === ContractStatus.VOID || contract.status === ContractStatus.TERMINATED) {
      throw new BadRequestException(`Cannot fund escrow for contract in ${contract.status} state`);
    }

    const breakdown = await this.calculateEscrowBreakdown(dto.contractId);
    const providerRef = `ESCROW-INIT-${contract.id.substring(0, 8)}-${Date.now()}`;

    // Create initiated escrow transaction
    const transaction = await this.prisma.escrowTransaction.create({
      data: {
        contractId: contract.id,
        payerId: contract.tenantId,
        payeeId: contract.landlordId,
        amount: breakdown.totalPayableAmount,
        platformFee: breakdown.platformFeeAmount,
        netAmount: breakdown.monthlyRent, // First month rent to disburse to landlord on handover
        currency: breakdown.currency,
        type: TransactionType.INITIAL_ESCROW_PAYMENT,
        status: EscrowStatus.INITIATED,
        provider: dto.provider,
        providerReference: providerRef,
        releaseCondition: 'TENANT_HANDOVER_CONFIRMATION',
        metadata: {
          breakdown,
          initiatedBy: userId,
        },
      },
    });

    let paymentUrl = '';

    if (dto.provider === PaymentProvider.CHAPA) {
      const chapaRes = await this.chapaAdapter.initializePayment({
        amount: breakdown.totalPayableAmount,
        currency: breakdown.currency,
        email: contract.tenant.email || 'tenant@rentals.et',
        firstName: contract.tenant.fullNameEn.split(' ')[0] || 'Tenant',
        lastName: contract.tenant.fullNameEn.split(' ')[1] || 'Lessee',
        phone: contract.tenant.phone,
        txRef: providerRef,
        callbackUrl: `${this.configService.get('APP_BASE_URL')}/escrow/webhook/chapa`,
        returnUrl: dto.returnUrl || `${this.configService.get('FRONTEND_URL')}/contracts/${contract.id}`,
        customization: {
          title: `Rental Escrow: ${contract.contractNumber}`,
          description: `Deposit + 1st Month Rent for ${contract.property.subcity} Woreda ${contract.property.woreda}`,
        },
      });
      paymentUrl = chapaRes.checkoutUrl;
    } else if (dto.provider === PaymentProvider.TELEBIRR) {
      const telebirrRes = await this.telebirrAdapter.createOrder({
        outTradeNo: providerRef,
        totalAmount: breakdown.totalPayableAmount,
        subject: `Rental Escrow: ${contract.contractNumber}`,
        returnUrl: dto.returnUrl,
      });
      paymentUrl = telebirrRes.toPayUrl;
    }

    await this.prisma.escrowTransaction.update({
      where: { id: transaction.id },
      data: { providerPaymentUrl: paymentUrl },
    });

    return {
      success: true,
      transactionId: transaction.id,
      providerReference: providerRef,
      breakdown,
      checkoutUrl: paymentUrl,
    };
  }

  /**
   * Process incoming webhook callback from Chapa or Telebirr with pessimistic locking
   */
  async processPaymentSuccess(providerReference: string, provider: PaymentProvider, rawPayload?: any) {
    return await this.prisma.$transaction(async (tx) => {
      // Find transaction
      const escrowTx = await tx.escrowTransaction.findUnique({
        where: { providerReference },
      });

      if (!escrowTx) {
        throw new NotFoundException(`Escrow transaction with reference ${providerReference} not found`);
      }

      if (escrowTx.status === EscrowStatus.HELD) {
        this.logger.log(`Transaction ${providerReference} is already locked and held in escrow`);
        return { status: 'already_processed' };
      }

      // PESSIMISTIC ROW-LEVEL LOCK: Lock Contract record for update
      const [lockedContract]: any[] = await tx.$queryRaw`
        SELECT * FROM "Contract" WHERE "id" = ${escrowTx.contractId} FOR UPDATE
      `;

      if (!lockedContract) {
        throw new NotFoundException(`Locked contract not found: ${escrowTx.contractId}`);
      }

      // Update escrow transaction to HELD
      await tx.escrowTransaction.update({
        where: { id: escrowTx.id },
        data: {
          status: EscrowStatus.HELD,
          heldAt: new Date(),
          metadata: {
            ...(escrowTx.metadata as any),
            gatewayConfirmation: rawPayload || {},
          },
        },
      });

      // Update contract state to ESCROW_FUNDED
      await tx.contract.update({
        where: { id: lockedContract.id },
        data: {
          status: ContractStatus.ESCROW_FUNDED,
        },
      });

      this.logger.log(`Escrow successfully HELD for contract ${lockedContract.contractNumber}. Status transitioned to ESCROW_FUNDED.`);
      return { status: 'held', contractId: lockedContract.id };
    });
  }

  /**
   * Tenant confirms property handover and releases 1st month rent to Landlord
   */
  async confirmHandoverAndDisburse(tenantUserId: string, dto: ConfirmHandoverDto) {
    return await this.prisma.$transaction(async (tx) => {
      // PESSIMISTIC ROW-LEVEL LOCK: Prevent double disbursement race conditions
      const [contract]: any[] = await tx.$queryRaw`
        SELECT * FROM "Contract" WHERE "id" = ${dto.contractId} FOR UPDATE
      `;

      if (!contract) {
        throw new NotFoundException(`Contract ${dto.contractId} not found`);
      }

      if (contract.tenantId !== tenantUserId) {
        throw new ForbiddenException('Only the tenant on record can confirm property handover');
      }

      if (contract.status !== ContractStatus.ESCROW_FUNDED && contract.status !== ContractStatus.SIGNED_AND_REGISTERED) {
        throw new BadRequestException(`Handover confirmation requires contract to be funded. Current status: ${contract.status}`);
      }

      // Find held escrow transaction
      const heldTx = await tx.escrowTransaction.findFirst({
        where: {
          contractId: contract.id,
          type: TransactionType.INITIAL_ESCROW_PAYMENT,
          status: EscrowStatus.HELD,
        },
      });

      if (!heldTx) {
        throw new BadRequestException('No held funds available in escrow for this contract');
      }

      // Fetch landlord details for disbursement
      const landlord = await tx.user.findUnique({
        where: { id: contract.landlordId },
      });

      const rentDisbursementAmount = heldTx.netAmount; // 1st month rent

      // Execute disbursement adapter
      if (landlord.telebirrWalletPhone) {
        await this.telebirrAdapter.disburseToWallet({
          outTradeNo: `DISBURSE-${heldTx.id.substring(0, 8)}`,
          amount: rentDisbursementAmount,
          phone: landlord.telebirrWalletPhone,
        });
      } else if (landlord.bankAccountNumber) {
        await this.chapaAdapter.transferToLandlord({
          accountName: landlord.fullNameEn,
          accountNumber: landlord.bankAccountNumber,
          bankCode: 'CBE', // Commercial Bank of Ethiopia or configured bank
          amount: rentDisbursementAmount,
          reference: `RENT-${contract.contractNumber}`,
        });
      }

      // Record disbursement transaction
      await tx.escrowTransaction.create({
        data: {
          contractId: contract.id,
          payerId: contract.tenantId,
          payeeId: contract.landlordId,
          amount: rentDisbursementAmount,
          platformFee: 0,
          netAmount: rentDisbursementAmount,
          currency: contract.currency,
          type: TransactionType.FIRST_MONTH_RENT_DISBURSEMENT,
          status: EscrowStatus.RELEASED_TO_LANDLORD,
          provider: heldTx.provider,
          providerReference: `DISBURSED-${Date.now()}`,
          releasedAt: new Date(),
          metadata: {
            handoverInspectionNotes: dto.inspectionNotes,
            conditionRating: dto.conditionRating,
          },
        },
      });

      // Update original escrow tx to reflect disbursement of rent while holding deposit
      await tx.escrowTransaction.update({
        where: { id: heldTx.id },
        data: {
          status: EscrowStatus.RELEASED_TO_LANDLORD,
          releasedAt: new Date(),
        },
      });

      // Mark contract handover confirmed and active
      const nextStatus =
        contract.status === ContractStatus.SIGNED_AND_REGISTERED
          ? ContractStatus.ACTIVE
          : ContractStatus.ACTIVE;

      await tx.contract.update({
        where: { id: contract.id },
        data: {
          handoverConfirmedAt: new Date(),
          status: nextStatus,
        },
      });

      this.logger.log(`Property handover confirmed for contract ${contract.contractNumber}. 1st month rent disbursed to landlord.`);

      return {
        success: true,
        message: 'Handover confirmed. 1st month rent successfully disbursed to landlord. Security deposit remains secured in escrow.',
        disbursedAmount: rentDisbursementAmount,
        heldSecurityDeposit: contract.securityDeposit,
      };
    });
  }

  /**
   * Returns current escrow status and transaction ledger for a contract
   */
  async getEscrowStatus(contractId: string) {
    const contract = await this.prisma.contract.findUnique({
      where: { id: contractId },
      include: {
        escrowTransactions: {
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    if (!contract) {
      throw new NotFoundException(`Rental contract ${contractId} not found`);
    }

    const breakdown = await this.calculateEscrowBreakdown(contractId);

    return {
      contractNumber: contract.contractNumber,
      contractStatus: contract.status,
      breakdown,
      transactions: contract.escrowTransactions,
    };
  }
}
