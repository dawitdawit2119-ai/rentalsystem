import {
  Controller,
  Post,
  Get,
  Body,
  Param,
  UseGuards,
  HttpCode,
  HttpStatus,
  Query,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { EscrowPaymentService } from './escrow-payment.service';
import { InitiateEscrowDto, ConfirmHandoverDto } from './dto/payment.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { PaymentProvider } from '@prisma/client';

@ApiTags('Escrow & Rent Payments')
@Controller('escrow')
export class EscrowPaymentController {
  constructor(private readonly escrowService: EscrowPaymentService) {}

  @Get('breakdown/:contractId')
  @ApiOperation({
    summary: 'Calculate Escrow Breakdown',
    description: 'Computes 1st month rent, security deposit (max 2 months per Proclamation 1320/2024), and platform escrow fee.',
  })
  async getBreakdown(@Param('contractId') contractId: string) {
    return this.escrowService.calculateEscrowBreakdown(contractId);
  }

  @Post('initiate')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Initiate Escrow Funding (Tenant)',
    description: 'Generates checkout payment session with Chapa or Telebirr to hold rent and deposit in escrow.',
  })
  async initiateEscrow(@CurrentUser('id') userId: string, @Body() dto: InitiateEscrowDto) {
    return this.escrowService.initiateEscrowDeposit(userId, dto);
  }

  @Post('handover-confirm')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Confirm Property Handover (Tenant)',
    description: 'Tenant acknowledges receipt of keys and property condition, triggering release of 1st month rent to landlord while retaining deposit in escrow.',
  })
  async confirmHandover(@CurrentUser('id') userId: string, @Body() dto: ConfirmHandoverDto) {
    return this.escrowService.confirmHandoverAndDisburse(userId, dto);
  }

  @Post('webhook/chapa')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Chapa Payment Gateway Webhook' })
  async chapaWebhook(@Body() payload: any) {
    const txRef = payload.tx_ref || payload.data?.tx_ref;
    if (txRef) {
      await this.escrowService.processPaymentSuccess(txRef, PaymentProvider.CHAPA, payload);
    }
    return { status: 'acknowledged' };
  }

  @Post('webhook/telebirr')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Telebirr Payment Gateway Webhook' })
  async telebirrWebhook(@Body() payload: any) {
    const outTradeNo = payload.outTradeNo || payload.tradeNo;
    if (outTradeNo) {
      await this.escrowService.processPaymentSuccess(outTradeNo, PaymentProvider.TELEBIRR, payload);
    }
    return { status: 'acknowledged' };
  }

  @Get('status/:contractId')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Get Escrow Status & Transaction Ledger',
    description: 'Fetches current escrow transaction records and breakdown for a given rental contract.',
  })
  async getStatus(@Param('contractId') contractId: string) {
    return this.escrowService.getEscrowStatus(contractId);
  }
}
