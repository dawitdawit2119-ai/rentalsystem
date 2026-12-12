import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  Logger,
} from '@nestjs/common';
import { PrismaService } from '../../common/prisma/prisma.service';
import { LeasePdfService } from '../pdf-generation/lease-pdf.service';
import { RegisterContractDto, RejectContractDto, WoredaFilterDto } from './dto/woreda-portal.dto';
import {
  ContractStatus,
  ComplianceStatus,
  UserRole,
} from '@prisma/client';
import { PROCLAMATION_1320_2024 } from '../../common/constants/proclamation.constants';
import * as fs from 'fs';
import * as path from 'path';

@Injectable()
export class WoredaPortalService {
  private readonly logger = new Logger(WoredaPortalService.name);
  private readonly storageDir: string;

  constructor(
    private readonly prisma: PrismaService,
    private readonly leasePdfService: LeasePdfService,
  ) {
    this.storageDir = path.resolve(process.cwd(), 'storage', 'leases');
    if (!fs.existsSync(this.storageDir)) {
      fs.mkdirSync(this.storageDir, { recursive: true });
    }
  }

  /**
   * Generates a unique official Woreda registration certificate number
   */
  private generateRegistrationNumber(subcity: string, woreda: string): string {
    const year = new Date().getFullYear();
    const cleanSubcity = subcity.replace(/[^a-zA-Z0-9]/g, '').toUpperCase().substring(0, 4);
    const cleanWoreda = woreda.replace(/[^a-zA-Z0-9]/g, '').toUpperCase();
    const sequence = Math.floor(10000 + Math.random() * 90000);
    return `REG-ET-${year}-${cleanSubcity}-W${cleanWoreda}-${sequence}`;
  }

  /**
   * Registers and officially certifies a rental agreement with the Woreda seal
   */
  async registerContract(officialUserId: string, dto: RegisterContractDto) {
    const official = await this.prisma.woredaOfficial.findUnique({
      where: { userId: officialUserId },
      include: { user: true },
    });

    if (!official || !official.isActive) {
      throw new ForbiddenException('User is not an active Woreda Registration Officer');
    }

    const contract = await this.prisma.contract.findUnique({
      where: { id: dto.contractId },
      include: {
        property: true,
        landlord: true,
        tenant: true,
        signatures: { include: { signer: true } },
      },
    });

    if (!contract) {
      throw new NotFoundException(`Rental contract ${dto.contractId} not found`);
    }

    // Strict jurisdiction check
    const prop = contract.property;
    const jurisdictionMatch =
      official.region.toLowerCase() === prop.region.toLowerCase() &&
      official.subcity.toLowerCase() === prop.subcity.toLowerCase() &&
      official.woreda.toLowerCase() === prop.woreda.toLowerCase();

    if (!jurisdictionMatch) {
      throw new ForbiddenException(
        `Jurisdiction Violation: Property is situated in [${prop.region}, ${prop.subcity}, Woreda ${prop.woreda}], but official is assigned to [${official.region}, ${official.subcity}, Woreda ${official.woreda}]`,
      );
    }

    // Check if contract is signed by both parties
    if (contract.signatures.length < 2) {
      throw new BadRequestException('Contract must be digitally signed by both Landlord and Tenant before registration');
    }

    // Check 30-day compliance deadline
    const now = new Date();
    let isLateRegistration = false;
    if (contract.registrationDeadline && now > contract.registrationDeadline) {
      isLateRegistration = true;
      this.logger.warn(
        `Contract ${contract.contractNumber} is being registered AFTER the 30-day statutory window of Proclamation 1320/2024`,
      );
    }

    const registrationNumber = this.generateRegistrationNumber(official.subcity, official.woreda);
    const registeredAt = new Date();

    // Re-generate and stamp bilingual PDF with official Woreda seal
    const pdfResult = await this.leasePdfService.generateLeaseAgreementPdf({
      contractId: contract.id,
      contractNumber: contract.contractNumber,
      landlord: {
        fullNameEn: contract.landlord.fullNameEn,
        fullNameAm: contract.landlord.fullNameAm,
        phone: contract.landlord.phone,
        finHash: contract.landlord.finHash,
      },
      tenant: {
        fullNameEn: contract.tenant.fullNameEn,
        fullNameAm: contract.tenant.fullNameAm,
        phone: contract.tenant.phone,
        finHash: contract.tenant.finHash,
      },
      property: {
        propertyType: contract.property.propertyType,
        region: contract.property.region,
        subcity: contract.property.subcity,
        woreda: contract.property.woreda,
        houseNumber: contract.property.houseNumber,
        bedrooms: contract.property.bedrooms,
        bathrooms: contract.property.bathrooms,
        titleDeedNumber: dto.cadastreReference || contract.property.titleDeedNumber,
      },
      financials: {
        monthlyRent: contract.rentAmount,
        securityDeposit: contract.securityDeposit,
        platformFee: contract.platformFee,
        currency: contract.currency,
      },
      terms: {
        leaseDurationMonths: contract.leaseDurationMonths,
        startDate: contract.startDate.toISOString().split('T')[0],
        endDate: contract.endDate.toISOString().split('T')[0],
        signedAt: contract.signedAt ? contract.signedAt.toISOString() : undefined,
        registeredAt: registeredAt.toISOString(),
        registrationNumber,
        woredaOfficialName: `${official.user.fullNameEn} (${official.employeeId})`,
      },
      signatures: contract.signatures.map((s) => ({
        role: s.signerRole,
        signerName: s.signer.fullNameEn,
        finHash: s.faydaFinHash,
        signatureHash: s.signatureHash,
        signedAt: s.signedAt.toISOString(),
        otpTransactionId: s.otpTransactionId,
      })),
    });

    // Write updated sealed PDF
    const pdfFilePath = path.join(this.storageDir, `${contract.contractNumber}.pdf`);
    fs.writeFileSync(pdfFilePath, pdfResult.pdfBuffer);

    // Transition contract state to SIGNED_AND_REGISTERED
    const updatedContract = await this.prisma.contract.update({
      where: { id: contract.id },
      data: {
        status:
          contract.status === ContractStatus.ACTIVE
            ? ContractStatus.ACTIVE
            : ContractStatus.SIGNED_AND_REGISTERED,
        complianceStatus: ComplianceStatus.COMPLIANT,
        registeredAt,
        registrationNumber,
        woredaOfficialId: official.id,
        pdfHash: pdfResult.pdfHash,
      },
      include: {
        property: true,
        landlord: true,
        tenant: true,
        woredaRegistrar: true,
      },
    });

    this.logger.log(
      `Contract ${contract.contractNumber} successfully registered and certified by Woreda Official ${official.employeeId}. Seal: ${registrationNumber}`,
    );

    return {
      success: true,
      message: 'Rental contract officially registered and sealed under Proclamation No. 1320/2024',
      registrationNumber,
      registeredAt,
      isLateRegistration,
      contract: updatedContract,
    };
  }

  /**
   * Rejects registration of a rental contract
   */
  async rejectContract(officialUserId: string, dto: RejectContractDto) {
    const official = await this.prisma.woredaOfficial.findUnique({
      where: { userId: officialUserId },
    });

    if (!official) {
      throw new ForbiddenException('Only registered Woreda officials can reject registration');
    }

    const contract = await this.prisma.contract.findUnique({
      where: { id: dto.contractId },
      include: { property: true },
    });

    if (!contract) {
      throw new NotFoundException(`Rental contract ${dto.contractId} not found`);
    }

    return await this.prisma.contract.update({
      where: { id: contract.id },
      data: {
        complianceStatus: ComplianceStatus.REJECTED,
        termsAndConditions: `${contract.termsAndConditions || ''}\n[REJECTION NOTICE]: ${dto.rejectionReason}`,
      },
    });
  }

  /**
   * Retrieves dashboard statistics and 30-day compliance metrics within official's jurisdiction
   */
  async getJurisdictionStats(officialUserId: string) {
    const official = await this.prisma.woredaOfficial.findUnique({
      where: { userId: officialUserId },
    });

    if (!official) {
      throw new ForbiddenException('Official profile not found');
    }

    const { region, subcity, woreda } = official;
    const propertyWhere = {
      property: {
        region: { equals: region, mode: 'insensitive' as const },
        subcity: { equals: subcity, mode: 'insensitive' as const },
        woreda: { equals: woreda, mode: 'insensitive' as const },
      },
    };

    const now = new Date();

    const [totalContracts, registeredCount, pendingRegistrationCount, activeLeases] =
      await Promise.all([
        this.prisma.contract.count({ where: propertyWhere }),
        this.prisma.contract.count({
          where: {
            ...propertyWhere,
            complianceStatus: ComplianceStatus.COMPLIANT,
          },
        }),
        this.prisma.contract.count({
          where: {
            ...propertyWhere,
            complianceStatus: ComplianceStatus.PENDING_REGISTRATION,
          },
        }),
        this.prisma.contract.count({
          where: {
            ...propertyWhere,
            status: ContractStatus.ACTIVE,
          },
        }),
      ]);

    // Count overdue contracts (signed > 30 days ago and not yet registered)
    const overdueCount = await this.prisma.contract.count({
      where: {
        ...propertyWhere,
        registeredAt: null,
        signedAt: { not: null },
        registrationDeadline: { lt: now },
      },
    });

    return {
      jurisdiction: {
        region,
        subcity,
        woreda,
        department: official.department,
        proclamation: PROCLAMATION_1320_2024.PROCLAMATION_NUMBER,
      },
      stats: {
        totalContracts,
        registeredCompliant: registeredCount,
        pendingWithin30Days: Math.max(0, pendingRegistrationCount - overdueCount),
        overdueNonCompliant: overdueCount,
        activeLeases,
      },
    };
  }

  /**
   * Lists contracts situated in official's jurisdiction with pagination & filters
   */
  async getJurisdictionContracts(officialUserId: string, filter: WoredaFilterDto) {
    const official = await this.prisma.woredaOfficial.findUnique({
      where: { userId: officialUserId },
    });

    if (!official) {
      throw new ForbiddenException('Official profile not found');
    }

    const page = filter.page || 1;
    const limit = filter.limit || 20;
    const skip = (page - 1) * limit;

    const where: any = {
      property: {
        region: { equals: official.region, mode: 'insensitive' },
        subcity: { equals: official.subcity, mode: 'insensitive' },
        woreda: { equals: official.woreda, mode: 'insensitive' },
      },
    };

    if (filter.status) {
      where.status = filter.status;
    }

    if (filter.complianceStatus) {
      where.complianceStatus = filter.complianceStatus;
    }

    const [total, contracts] = await Promise.all([
      this.prisma.contract.count({ where }),
      this.prisma.contract.findMany({
        where,
        include: {
          property: true,
          landlord: { select: { fullNameEn: true, phone: true } },
          tenant: { select: { fullNameEn: true, phone: true } },
        },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
    ]);

    // Augment with 30-day compliance calculation
    const now = Date.now();
    const enrichedContracts = contracts.map((c) => {
      let daysRemaining = null;
      let isOverdue = false;

      if (c.signedAt && c.registrationDeadline) {
        const msRemaining = new Date(c.registrationDeadline).getTime() - now;
        daysRemaining = Math.ceil(msRemaining / (1000 * 60 * 60 * 24));
        isOverdue = daysRemaining < 0 && !c.registeredAt;
      }

      return {
        ...c,
        complianceInfo: {
          daysRemaining: daysRemaining !== null ? Math.max(0, daysRemaining) : null,
          isOverdue,
          statutoryDeadlineDays: PROCLAMATION_1320_2024.REGISTRATION_DEADLINE_DAYS,
        },
      };
    });

    return {
      data: enrichedContracts,
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  /**
   * Fetches contracts that have breached the 30-day registration limit under Proclamation 1320/2024
   */
  async getOverdueContracts(officialUserId: string) {
    const official = await this.prisma.woredaOfficial.findUnique({
      where: { userId: officialUserId },
    });

    if (!official) {
      throw new ForbiddenException('Official profile not found');
    }

    const now = new Date();

    return this.prisma.contract.findMany({
      where: {
        property: {
          region: { equals: official.region, mode: 'insensitive' },
          subcity: { equals: official.subcity, mode: 'insensitive' },
          woreda: { equals: official.woreda, mode: 'insensitive' },
        },
        registeredAt: null,
        signedAt: { not: null },
        registrationDeadline: { lt: now },
      },
      include: {
        property: true,
        landlord: true,
        tenant: true,
      },
      orderBy: { registrationDeadline: 'asc' },
    });
  }
}
