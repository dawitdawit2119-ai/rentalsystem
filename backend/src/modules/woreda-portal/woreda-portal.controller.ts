import {
  Controller,
  Post,
  Get,
  Body,
  Query,
  UseGuards,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { WoredaPortalService } from './woreda-portal.service';
import { RegisterContractDto, RejectContractDto, WoredaFilterDto } from './dto/woreda-portal.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { WoredaJurisdictionGuard } from '../../common/guards/woreda-jurisdiction.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Woreda Housing Administration Portal')
@Controller('woreda-portal')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.WOREDA_OFFICIAL, UserRole.PLATFORM_ADMIN)
@ApiBearerAuth()
export class WoredaPortalController {
  constructor(private readonly woredaService: WoredaPortalService) {}

  @Get('stats')
  @ApiOperation({
    summary: 'Woreda Compliance & 30-Day Registration Statistics',
    description: 'Returns jurisdiction-scoped metrics: compliant contracts, pending within 30 days, and overdue contracts under Proclamation 1320/2024.',
  })
  async getStats(@CurrentUser('id') officialUserId: string) {
    return this.woredaService.getJurisdictionStats(officialUserId);
  }

  @Get('contracts')
  @ApiOperation({
    summary: 'List Contracts in Jurisdiction',
    description: 'Retrieves contracts filtered strictly by the official region, subcity, and woreda.',
  })
  async getContracts(
    @CurrentUser('id') officialUserId: string,
    @Query() filter: WoredaFilterDto,
  ) {
    return this.woredaService.getJurisdictionContracts(officialUserId, filter);
  }

  @Post('register')
  @UseGuards(WoredaJurisdictionGuard)
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Register and Certify Rental Contract (Woreda Official)',
    description: 'Enforces statutory jurisdiction check, issues official seal number, and re-stamps certified bilingual PDF.',
  })
  async registerContract(
    @CurrentUser('id') officialUserId: string,
    @Body() dto: RegisterContractDto,
  ) {
    return this.woredaService.registerContract(officialUserId, dto);
  }

  @Post('reject')
  @UseGuards(WoredaJurisdictionGuard)
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Reject Rental Contract Registration',
    description: 'Issues statutory rejection notice explaining legal or cadastre discrepancies.',
  })
  async rejectContract(
    @CurrentUser('id') officialUserId: string,
    @Body() dto: RejectContractDto,
  ) {
    return this.woredaService.rejectContract(officialUserId, dto);
  }

  @Get('overdue')
  @ApiOperation({
    summary: 'List Overdue Contracts Breaching 30-Day Statutory Deadline',
    description: 'Reports all executed contracts in official woreda that have exceeded the 30-calendar-day registration window of Proclamation 1320/2024.',
  })
  async getOverdueContracts(@CurrentUser('id') officialUserId: string) {
    return this.woredaService.getOverdueContracts(officialUserId);
  }
}
