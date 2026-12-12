import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  Logger,
} from '@nestjs/common';
import { PrismaService } from '../../common/prisma/prisma.service';
import { FaydaClientService } from '../fayda-integration/fayda-client.service';
import { FaydaCryptoService } from '../fayda-integration/fayda-crypto.service';
import { LeasePdfService } from '../pdf-generation/lease-pdf.service';
import { CreateContractDraftDto, SignContractWithOtpDto } from './dto/contract.dto';
import {
  ContractStatus,
  ComplianceStatus,
  SignerRole,
  UserRole,
} from '@prisma/client';
import { PROCLAMATION_1320_2024 } from '../../common/constants/proclamation.constants';
import * as fs from 'fs';
import * as path from 'path';

@Injectable()
export class ContractService {
  private readonly logger = new Logger(ContractService.name);
  private readonly storageDir: string;

  constructor(
    private readonly prisma: PrismaService,
    private readonly faydaClient: FaydaClientService,
    private readonly faydaCrypto: FaydaCryptoService,
    private readonly leasePdfService: LeasePdfService,
  ) {
    this.storageDir = path.resolve(process.cwd(), 'storage', 'leases');
    if (!fs.existsSync(this.storageDir)) {
      fs.mkdirSync(this.storageDir, { recursive: true });
    }
  }

  /**
   * Generates a standardized contract number compliant with regional conventions
   */
  private generateContractNumber(subcity: string, woreda: string): string {
    const year = new Date().getFullYear();
    const cleanSubcity = subcity.replace(/[^a-zA-Z0-9]/g, '').toUpperCase().substring(0, 4);
    const cleanWoreda = woreda.replace(/[^a-zA-Z0-9]/g, '').toUpperCase();
    const randomSuffix = Math.floor(1000 + Math.random() * 9000);
    return `ET-RENT-${year}-${cleanSubcity}-W${cleanWoreda}-${randomSuffix}`;
  }

  /**
   * Landlord drafts a new lease contract
   */
  async createDraft(landlordId: string, dto: CreateContractDraftDto) {
    // 1. Verify property ownership
    const property = await this.prisma.property.findUnique({
      where: { id: dto.propertyId },
    });

    if (!property) {
      throw new NotFoundException(`Property ${dto.propertyId} not found`);
    }

    if (property.landlordId !== landlordId) {
      throw new ForbiddenException('You can only create lease agreements for properties you own');
    }

    // 2. Strict statutory check: Security deposit cannot exceed 2 months rent under Proclamation 1320/2024
    const maxAllowedDeposit = dto.rentAmount * PROCLAMATION_1320_2024.MAX_SECURITY_DEPOSIT_MONTHS;
    if (dto.securityDeposit > maxAllowedDeposit) {
      throw new BadRequestException(
        `Proclamation No. 1320/2024 (Art. 8) Violation: Security deposit of ETB ${dto.securityDeposit} exceeds the maximum statutory cap of 2 months rent (ETB ${maxAllowedDeposit}).`,
      );
    }

    // 3. Locate or resolve Tenant
    const tenantIdentifier = dto.tenantIdentifier.trim();
    let tenant = await this.prisma.user.findFirst({
      where: {
        OR: [
          { phone: tenantIdentifier },
          { finHash: this.faydaCrypto.hashFin(tenantIdentifier) },
        ],
      },
    });

    if (!tenant) {
      // Create provisional placeholder tenant profile pending Fayda login
      tenant = await this.prisma.user.create({
        data: {
          finHash: this.faydaCrypto.hashFin(tenantIdentifier),
          fullNameEn: 'Designated Tenant',
          phone: tenantIdentifier.startsWith('+') ? tenantIdentifier : `+251${tenantIdentifier.replace(/^0/, '')}`,
          role: UserRole.TENANT,
          isVerified: false,
        },
      });
    }

    if (tenant.id === landlordId) {
      throw new BadRequestException('Lessor and Lessee cannot be the same entity');
    }

    // 4. Calculate escrow platform fee (2.5%)
    const platformFee = parseFloat(
      ((dto.rentAmount * PROCLAMATION_1320_2024.ESCROW_PLATFORM_FEE_DEFAULT_PERCENT) / 100).toFixed(2),
    );
    const totalInitialEscrow = parseFloat(
      (dto.rentAmount + dto.securityDeposit + platformFee).toFixed(2),
    );

    const contractNumber = this.generateContractNumber(property.subcity, property.woreda);

    const contract = await this.prisma.contract.create({
      data: {
        contractNumber,
        propertyId: property.id,
        landlordId,
        tenantId: tenant.id,
        status: ContractStatus.DRAFT,
        complianceStatus: ComplianceStatus.PENDING_REGISTRATION,
        rentAmount: dto.rentAmount,
        securityDeposit: dto.securityDeposit,
        platformFee,
        totalInitialEscrow,
        currency: PROCLAMATION_1320_2024.DEFAULT_CURRENCY,
        leaseDurationMonths: dto.leaseDurationMonths,
        startDate: new Date(dto.startDate),
        endDate: new Date(dto.endDate),
        termsAndConditions: dto.termsAndConditions,
        utilityResponsibilities: dto.utilityResponsibilities as any,
      },
      include: {
        property: true,
        landlord: true,
        tenant: true,
      },
    });

    this.logger.log(`Created new contract draft: ${contract.contractNumber} (ID: ${contract.id})`);
    return contract;
  }

  /**
   * Submit draft to lock terms and invite tenant signature
   */
  async submitForSignatures(landlordId: string, contractId: string) {
    const contract = await this.prisma.contract.findUnique({
      where: { id: contractId },
    });

    if (!contract) {
      throw new NotFoundException(`Contract ${contractId} not found`);
    }

    if (contract.landlordId !== landlordId) {
      throw new ForbiddenException('Only the landlord can submit the contract for signature execution');
    }

    if (contract.status !== ContractStatus.DRAFT) {
      throw new BadRequestException(`Contract cannot be submitted from status: ${contract.status}`);
    }

    return await this.prisma.contract.update({
      where: { id: contractId },
      data: { status: ContractStatus.AWAITING_SIGNATURES },
      include: { property: true, landlord: true, tenant: true },
    });
  }

  /**
   * Cryptographically signs contract using Fayda National ID OTP authentication
   * Protected by Pessimistic Locking (SELECT ... FOR UPDATE) to avoid concurrent signature race conditions.
   */
  async signContractWithFaydaOtp(
    userId: string,
    contractId: string,
    dto: SignContractWithOtpDto,
    ipAddress?: string,
    userAgent?: string,
  ) {
    return await this.prisma.$transaction(async (tx) => {
      // 1. PESSIMISTIC LOCK: Lock contract row
      const [contract]: any[] = await tx.$queryRaw`
        SELECT * FROM "Contract" WHERE "id" = ${contractId} FOR UPDATE
      `;

      if (!contract) {
        throw new NotFoundException(`Rental contract ${contractId} not found`);
      }

      if (
        contract.status !== ContractStatus.AWAITING_SIGNATURES &&
        contract.status !== ContractStatus.ESCROW_FUNDED
      ) {
        throw new BadRequestException(
          `Contract is not ready for signature execution. Current status: ${contract.status}`,
        );
      }

      // Determine signer role
      let signerRole: SignerRole;
      if (userId === contract.landlordId) {
        signerRole = SignerRole.LANDLORD;
      } else if (userId === contract.tenantId) {
        signerRole = SignerRole.TENANT;
      } else {
        throw new ForbiddenException('You are not a designated party (landlord or tenant) on this contract');
      }

      // Check if this party already signed
      const existingSig = await tx.contractSignature.findUnique({
        where: {
          contractId_signerRole: {
            contractId: contract.id,
            signerRole,
          },
        },
      });

      if (existingSig) {
        throw new BadRequestException(`You have already executed your cryptographic signature on this contract.`);
      }

      // 2. Fayda OTP Verification
      const kyc = await this.faydaClient.verifyOtp(dto.transactionId, dto.otpCode, dto.fin);

      // Verify user FIN hash matches
      const signerUser = await tx.user.findUnique({ where: { id: userId } });
      if (signerUser.finHash !== kyc.finHash) {
        throw new BadRequestException('Fayda identity mismatch. Verified FIN does not match logged-in account.');
      }

      // 3. Cryptographic Signature Generation
      const signatureHash = this.faydaCrypto.generateContractSignatureHash({
        contractId: contract.id,
        signerFinHash: kyc.finHash,
        rentAmount: contract.rentAmount,
        securityDeposit: contract.securityDeposit,
        startDate: contract.startDate.toISOString(),
        endDate: contract.endDate.toISOString(),
        timestamp: new Date().toISOString(),
      });

      // 4. Record signature
      await tx.contractSignature.create({
        data: {
          contractId: contract.id,
          signerId: userId,
          signerRole,
          faydaFinHash: kyc.finHash,
          otpTransactionId: dto.transactionId,
          signatureHash,
          ipAddress,
          userAgent,
        },
      });

      // 5. Check if both parties have now signed
      const allSignatures = await tx.contractSignature.findMany({
        where: { contractId: contract.id },
      });

      const hasLandlordSigned = allSignatures.some((s) => s.signerRole === SignerRole.LANDLORD);
      const hasTenantSigned = allSignatures.some((s) => s.signerRole === SignerRole.TENANT);

      let fullySigned = hasLandlordSigned && hasTenantSigned;
      let updatedContract = contract;

      if (fullySigned) {
        const signedAt = new Date();
        // Mandatory Proclamation 1320/2024: 30-Day Registration Deadline
        const registrationDeadline = new Date(
          signedAt.getTime() + PROCLAMATION_1320_2024.REGISTRATION_DEADLINE_DAYS * 24 * 60 * 60 * 1000,
        );

        // Fetch property & parties for PDF rendering
        const fullContractData = await tx.contract.findUnique({
          where: { id: contract.id },
          include: {
            property: true,
            landlord: true,
            tenant: true,
            signatures: { include: { signer: true } },
          },
        });

        // Generate bilingual certified PDF
        const pdfResult = await this.leasePdfService.generateLeaseAgreementPdf({
          contractId: fullContractData.id,
          contractNumber: fullContractData.contractNumber,
          landlord: {
            fullNameEn: fullContractData.landlord.fullNameEn,
            fullNameAm: fullContractData.landlord.fullNameAm,
            phone: fullContractData.landlord.phone,
            finHash: fullContractData.landlord.finHash,
          },
          tenant: {
            fullNameEn: fullContractData.tenant.fullNameEn,
            fullNameAm: fullContractData.tenant.fullNameAm,
            phone: fullContractData.tenant.phone,
            finHash: fullContractData.tenant.finHash,
          },
          property: {
            propertyType: fullContractData.property.propertyType,
            region: fullContractData.property.region,
            subcity: fullContractData.property.subcity,
            woreda: fullContractData.property.woreda,
            houseNumber: fullContractData.property.houseNumber,
            bedrooms: fullContractData.property.bedrooms,
            bathrooms: fullContractData.property.bathrooms,
            titleDeedNumber: fullContractData.property.titleDeedNumber,
          },
          financials: {
            monthlyRent: fullContractData.rentAmount,
            securityDeposit: fullContractData.securityDeposit,
            platformFee: fullContractData.platformFee,
            currency: fullContractData.currency,
          },
          terms: {
            leaseDurationMonths: fullContractData.leaseDurationMonths,
            startDate: fullContractData.startDate.toISOString().split('T')[0],
            endDate: fullContractData.endDate.toISOString().split('T')[0],
            signedAt: signedAt.toISOString(),
          },
          signatures: fullContractData.signatures.map((s) => ({
            role: s.signerRole,
            signerName: s.signer.fullNameEn,
            finHash: s.faydaFinHash,
            signatureHash: s.signatureHash,
            signedAt: s.signedAt.toISOString(),
            otpTransactionId: s.otpTransactionId,
          })),
        });

        // Save PDF to persistent storage
        const pdfFilePath = path.join(this.storageDir, `${fullContractData.contractNumber}.pdf`);
        fs.writeFileSync(pdfFilePath, pdfResult.pdfBuffer);

        // Update contract record with execution details and 30-day statutory countdown
        updatedContract = await tx.contract.update({
          where: { id: contract.id },
          data: {
            signedAt,
            registrationDeadline,
            pdfUrl: `/contracts/${fullContractData.id}/pdf`,
            pdfHash: pdfResult.pdfHash,
            qrCodeData: pdfResult.verificationUrl,
          },
        });

        this.logger.log(`Contract ${contract.contractNumber} fully executed by both parties. 30-day registration clock activated.`);
      }

      return {
        success: true,
        contractId: contract.id,
        signerRole,
        fullySigned,
        signatureHash,
      };
    });
  }

  /**
   * Retrieves contract by ID with compliance timeline calculations
   */
  async getContractById(contractId: string, userId: string) {
    const contract = await this.prisma.contract.findUnique({
      where: { id: contractId },
      include: {
        property: true,
        landlord: true,
        tenant: true,
        signatures: {
          include: { signer: { select: { fullNameEn: true, fullNameAm: true, role: true } } },
        },
        escrowTransactions: true,
        woredaRegistrar: true,
      },
    });

    if (!contract) {
      throw new NotFoundException(`Rental contract ${contractId} not found`);
    }

    // Proclamation No. 1320/2024 Compliance Metrics
    let complianceMetrics = null;
    if (contract.signedAt && contract.registrationDeadline) {
      const now = Date.now();
      const deadline = new Date(contract.registrationDeadline).getTime();
      const msRemaining = deadline - now;
      const daysRemaining = Math.ceil(msRemaining / (1000 * 60 * 60 * 24));
      const isOverdue = daysRemaining < 0 && !contract.registeredAt;

      complianceMetrics = {
        signedAt: contract.signedAt,
        registrationDeadline: contract.registrationDeadline,
        daysRemaining: Math.max(0, daysRemaining),
        isOverdue,
        proclamationReference: PROCLAMATION_1320_2024.PROCLAMATION_NUMBER,
        statutoryRegistrationWindowDays: PROCLAMATION_1320_2024.REGISTRATION_DEADLINE_DAYS,
      };
    }

    return {
      ...contract,
      complianceMetrics,
    };
  }

  /**
   * Download generated bilingual contract PDF
   */
  async getContractPdfBuffer(contractId: string): Promise<{ buffer: Buffer; filename: string }> {
    const contract = await this.prisma.contract.findUnique({
      where: { id: contractId },
    });

    if (!contract) {
      throw new NotFoundException(`Contract ${contractId} not found`);
    }

    const pdfFilePath = path.join(this.storageDir, `${contract.contractNumber}.pdf`);
    if (fs.existsSync(pdfFilePath)) {
      return {
        buffer: fs.readFileSync(pdfFilePath),
        filename: `${contract.contractNumber}.pdf`,
      };
    }

    // If PDF file not generated yet, regenerate dynamically
    const fullData = await this.getContractById(contractId, contract.landlordId);
    const pdfResult = await this.leasePdfService.generateLeaseAgreementPdf({
      contractId: fullData.id,
      contractNumber: fullData.contractNumber,
      landlord: {
        fullNameEn: fullData.landlord.fullNameEn,
        fullNameAm: fullData.landlord.fullNameAm,
        phone: fullData.landlord.phone,
        finHash: fullData.landlord.finHash,
      },
      tenant: {
        fullNameEn: fullData.tenant.fullNameEn,
        fullNameAm: fullData.tenant.fullNameAm,
        phone: fullData.tenant.phone,
        finHash: fullData.tenant.finHash,
      },
      property: {
        propertyType: fullData.property.propertyType,
        region: fullData.property.region,
        subcity: fullData.property.subcity,
        woreda: fullData.property.woreda,
        houseNumber: fullData.property.houseNumber,
        bedrooms: fullData.property.bedrooms,
        bathrooms: fullData.property.bathrooms,
        titleDeedNumber: fullData.property.titleDeedNumber,
      },
      financials: {
        monthlyRent: fullData.rentAmount,
        securityDeposit: fullData.securityDeposit,
        platformFee: fullData.platformFee,
        currency: fullData.currency,
      },
      terms: {
        leaseDurationMonths: fullData.leaseDurationMonths,
        startDate: fullData.startDate.toISOString().split('T')[0],
        endDate: fullData.endDate.toISOString().split('T')[0],
        signedAt: fullData.signedAt?.toISOString(),
        registeredAt: fullData.registeredAt?.toISOString(),
        registrationNumber: fullData.registrationNumber,
      },
      signatures: fullData.signatures.map((s) => ({
        role: s.signerRole,
        signerName: s.signer.fullNameEn,
        finHash: s.faydaFinHash,
        signatureHash: s.signatureHash,
        signedAt: s.signedAt.toISOString(),
        otpTransactionId: s.otpTransactionId,
      })),
    });

    fs.writeFileSync(pdfFilePath, pdfResult.pdfBuffer);
    return {
      buffer: pdfResult.pdfBuffer,
      filename: `${contract.contractNumber}.pdf`,
    };
  }

  /**
   * Retrieves all contracts involving the current user
   */
  async getUserContracts(userId: string) {
    return this.prisma.contract.findMany({
      where: {
        OR: [{ landlordId: userId }, { tenantId: userId }],
      },
      include: {
        property: true,
        landlord: { select: { fullNameEn: true, phone: true } },
        tenant: { select: { fullNameEn: true, phone: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
  }
}
