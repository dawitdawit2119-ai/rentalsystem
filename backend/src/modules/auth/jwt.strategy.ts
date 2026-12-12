import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../../common/prisma/prisma.service';

export interface JwtPayload {
  sub: string;
  finHash: string;
  phone: string;
  role: string;
  iat?: number;
  exp?: number;
}

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(
    private readonly configService: ConfigService,
    private readonly prisma: PrismaService,
  ) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: configService.get<string>(
        'JWT_SECRET',
        'super_secret_jwt_key_ethiopian_rental_platform_2024_secure_entropy_key!',
      ),
    });
  }

  async validate(payload: JwtPayload) {
    const user = await this.prisma.user.findUnique({
      where: { id: payload.sub },
      include: {
        woredaProfile: true,
      },
    });

    if (!user) {
      throw new UnauthorizedException('User session does not exist or has been revoked');
    }

    return {
      id: user.id,
      finHash: user.finHash,
      fullNameEn: user.fullNameEn,
      fullNameAm: user.fullNameAm,
      phone: user.phone,
      role: user.role,
      woredaProfile: user.woredaProfile
        ? {
            id: user.woredaProfile.id,
            region: user.woredaProfile.region,
            subcity: user.woredaProfile.subcity,
            woreda: user.woredaProfile.woreda,
            employeeId: user.woredaProfile.employeeId,
          }
        : null,
    };
  }
}
