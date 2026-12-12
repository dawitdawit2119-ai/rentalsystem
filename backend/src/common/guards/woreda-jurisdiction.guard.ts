import {
  Injectable,
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UserRole } from '@prisma/client';

@Injectable()
export class WoredaJurisdictionGuard implements CanActivate {
  constructor(private readonly prisma: PrismaService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const user = request.user;

    if (!user) {
      throw new ForbiddenException('User context is not authenticated');
    }

    // Platform Admins have nationwide administrative oversight
    if (user.role === UserRole.PLATFORM_ADMIN) {
      return true;
    }

    // Must be WOREDA_OFFICIAL
    if (user.role !== UserRole.WOREDA_OFFICIAL) {
      throw new ForbiddenException('Endpoint restricted strictly to registered Woreda Officials');
    }

    // Fetch official profile
    const official = await this.prisma.woredaOfficial.findUnique({
      where: { userId: user.id },
    });

    if (!official || !official.isActive) {
      throw new ForbiddenException('Official profile not found or inactive');
    }

    // Attach official's jurisdiction to request for controller convenience
    request.officialJurisdiction = {
      officialId: official.id,
      region: official.region,
      subcity: official.subcity,
      woreda: official.woreda,
    };

    // If request contains a contractId param or body
    const contractId = request.params?.contractId || request.body?.contractId;
    if (contractId) {
      const contract = await this.prisma.contract.findUnique({
        where: { id: contractId },
        include: { property: true },
      });

      if (!contract) {
        throw new NotFoundException(`Rental contract ${contractId} not found`);
      }

      const prop = contract.property;
      const matchesJurisdiction =
        official.region.toLowerCase() === prop.region.toLowerCase() &&
        official.subcity.toLowerCase() === prop.subcity.toLowerCase() &&
        official.woreda.toLowerCase() === prop.woreda.toLowerCase();

      if (!matchesJurisdiction) {
        throw new ForbiddenException(
          `Jurisdiction Mismatch: Contract property is located in [${prop.region}, ${prop.subcity}, Woreda ${prop.woreda}], but official is assigned to [${official.region}, ${official.subcity}, Woreda ${official.woreda}]`,
        );
      }
    }

    return true;
  }
}
