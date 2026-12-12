import {
  Injectable,
  BadRequestException,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../../common/prisma/prisma.service';
import { FaydaClientService } from '../fayda-integration/fayda-client.service';
import { FaydaCryptoService } from '../fayda-integration/fayda-crypto.service';
import { RequestFaydaOtpDto, VerifyFaydaOtpDto, AuthResponseDto } from './dto/fayda-auth.dto';
import { UserRole } from '@prisma/client';

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
    private readonly faydaClient: FaydaClientService,
    private readonly faydaCrypto: FaydaCryptoService,
  ) {}

  /**
   * Dispatches an OTP verification request through Fayda National Identity Service
   */
  async requestOtp(dto: RequestFaydaOtpDto) {
    const finHash = this.faydaCrypto.hashFin(dto.fin);
    this.logger.log(`Initiating Fayda OTP request for FIN Hash: ${finHash.substring(0, 10)}...`);

    const result = await this.faydaClient.sendOtp(dto.fin, dto.phone);

    return {
      success: true,
      message: `OTP successfully dispatched to registered phone ending with ${result.maskedPhone.slice(-4)}`,
      data: result,
    };
  }

  /**
   * Verifies the SMS OTP with Fayda authority, ingests verified demographic KYC assertions,
   * creates/updates the User record (storing strictly finHash, NEVER raw FIN),
   * and issues an authentication JWT.
   */
  async verifyAndAuthenticate(dto: VerifyFaydaOtpDto): Promise<AuthResponseDto> {
    const finHash = this.faydaCrypto.hashFin(dto.fin);
    this.logger.log(`Verifying OTP for FIN Hash: ${finHash.substring(0, 10)}...`);

    // Complete Fayda eKYC verification
    const kyc = await this.faydaClient.verifyOtp(dto.transactionId, dto.otpCode, dto.fin);

    // Verify or register the user in Postgres
    let user = await this.prisma.user.findUnique({
      where: { finHash },
      include: { woredaProfile: true },
    });

    if (!user) {
      // Create fresh verified user from Fayda credentials
      user = await this.prisma.user.create({
        data: {
          finHash,
          fullNameEn: kyc.fullNameEn,
          fullNameAm: kyc.fullNameAm,
          phone: dto.fin ? (kyc.phone || '+251900000000') : '+251900000000',
          email: kyc.email,
          gender: kyc.gender,
          address: kyc.address,
          role: dto.role || UserRole.TENANT,
          isVerified: true,
          faydaKycData: {
            verifiedAt: new Date().toISOString(),
            faydaTransactionId: kyc.faydaTransactionId,
            signatureBase64: kyc.signatureBase64,
          },
        },
        include: { woredaProfile: true },
      });

      this.logger.log(`Created new verified platform user: ${user.id} (${user.fullNameEn}) with role ${user.role}`);
    } else {
      // Update phone/demographics if changed in Fayda
      user = await this.prisma.user.update({
        where: { id: user.id },
        data: {
          fullNameEn: kyc.fullNameEn,
          fullNameAm: kyc.fullNameAm,
          isVerified: true,
          faydaKycData: {
            lastVerifiedAt: new Date().toISOString(),
            faydaTransactionId: kyc.faydaTransactionId,
          },
        },
        include: { woredaProfile: true },
      });
    }

    // If role requested is WOREDA_OFFICIAL, ensure WoredaOfficial record is configured
    if (dto.role === UserRole.WOREDA_OFFICIAL) {
      if (!dto.region || !dto.subcity || !dto.woreda) {
        throw new BadRequestException('Woreda Official role requires region, subcity, and woreda specifications');
      }

      if (!user.woredaProfile) {
        const empId = dto.employeeId || `WOREDA-${dto.subcity.toUpperCase()}-${dto.woreda}-${Date.now().toString().slice(-4)}`;
        const woredaOfficial = await this.prisma.woredaOfficial.create({
          data: {
            userId: user.id,
            region: dto.region,
            subcity: dto.subcity,
            woreda: dto.woreda,
            employeeId: empId,
          },
        });

        // Update user role
        user = await this.prisma.user.update({
          where: { id: user.id },
          data: { role: UserRole.WOREDA_OFFICIAL },
          include: { woredaProfile: true },
        });
      }
    }

    // Generate JWT Access Token
    const payload = {
      sub: user.id,
      finHash: user.finHash,
      phone: user.phone,
      role: user.role,
    };

    const accessToken = this.jwtService.sign(payload);

    return {
      accessToken,
      user: {
        id: user.id,
        finHash: user.finHash,
        fullNameEn: user.fullNameEn,
        fullNameAm: user.fullNameAm,
        phone: user.phone,
        email: user.email,
        role: user.role,
        isVerified: user.isVerified,
        woredaJurisdiction: user.woredaProfile
          ? {
              region: user.woredaProfile.region,
              subcity: user.woredaProfile.subcity,
              woreda: user.woredaProfile.woreda,
              employeeId: user.woredaProfile.employeeId,
            }
          : undefined,
      },
    };
  }

  /**
   * Retrieves profile of currently authenticated user
   */
  async getProfile(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        woredaProfile: true,
        properties: true,
      },
    });

    if (!user) {
      throw new NotFoundException(`User with ID ${userId} not found`);
    }

    return user;
  }
}
