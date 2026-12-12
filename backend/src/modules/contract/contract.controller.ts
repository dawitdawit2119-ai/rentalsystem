import {
  Controller,
  Post,
  Get,
  Body,
  Param,
  UseGuards,
  Req,
  Res,
  HttpStatus,
  Headers,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { Response } from 'express';
import { ContractService } from './contract.service';
import { CreateContractDraftDto, SignContractWithOtpDto } from './dto/contract.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Rental Contracts')
@Controller('contracts')
export class ContractController {
  constructor(private readonly contractService: ContractService) {}

  @Post()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.LANDLORD, UserRole.PLATFORM_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Draft New Rental Contract (Landlord)',
    description: 'Initializes a residential lease agreement with statutory checks (e.g. deposit capped at max 2 months).',
  })
  async createDraft(
    @CurrentUser('id') landlordId: string,
    @Body() dto: CreateContractDraftDto,
  ) {
    return this.contractService.createDraft(landlordId, dto);
  }

  @Post(':id/submit')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.LANDLORD, UserRole.PLATFORM_ADMIN)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Submit Draft for Signatures',
    description: 'Locks contract terms and transitions state from DRAFT to AWAITING_SIGNATURES.',
  })
  async submitForSignatures(
    @CurrentUser('id') landlordId: string,
    @Param('id') contractId: string,
  ) {
    return this.contractService.submitForSignatures(landlordId, contractId);
  }

  @Post(':id/sign')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Sign Contract with Fayda National ID OTP',
    description: 'Executes digital signature using pessimistic row-level locking and Fayda OTP verification. Activates 30-day registration countdown once both parties execute.',
  })
  async signContract(
    @CurrentUser('id') userId: string,
    @Param('id') contractId: string,
    @Body() dto: SignContractWithOtpDto,
    @Req() req: any,
  ) {
    const ipAddress = req.ip || req.connection?.remoteAddress;
    const userAgent = req.headers['user-agent'];
    return this.contractService.signContractWithFaydaOtp(
      userId,
      contractId,
      dto,
      ipAddress,
      userAgent,
    );
  }

  @Get('my-contracts')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'List Contracts for Current User',
    description: 'Returns all contracts where user is lessor or lessee.',
  })
  async getUserContracts(@CurrentUser('id') userId: string) {
    return this.contractService.getUserContracts(userId);
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Get Contract Details & Compliance Status',
    description: 'Returns complete contract terms, signatures, escrow ledger, and 30-day Proclamation 1320/2024 compliance countdown.',
  })
  async getContract(
    @CurrentUser('id') userId: string,
    @Param('id') contractId: string,
  ) {
    return this.contractService.getContractById(contractId, userId);
  }

  @Get(':id/pdf')
  @ApiOperation({
    summary: 'Download Certified Bilingual Lease PDF',
    description: 'Streams the certified PDF with embedded QR code, digital signatures, and SHA-256 integrity hash.',
  })
  async downloadPdf(@Param('id') contractId: string, @Res() res: Response) {
    const { buffer, filename } = await this.contractService.getContractPdfBuffer(contractId);
    res.set({
      'Content-Type': 'application/pdf',
      'Content-Disposition': `attachment; filename="${filename}"`,
      'Content-Length': buffer.length,
    });
    res.status(HttpStatus.OK).end(buffer);
  }
}
