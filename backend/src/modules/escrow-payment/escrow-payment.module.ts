import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { EscrowPaymentService } from './escrow-payment.service';
import { EscrowPaymentController } from './escrow-payment.controller';
import { ChapaAdapter } from './adapters/chapa.adapter';
import { TelebirrAdapter } from './adapters/telebirr.adapter';

@Module({
  imports: [ConfigModule],
  controllers: [EscrowPaymentController],
  providers: [EscrowPaymentService, ChapaAdapter, TelebirrAdapter],
  exports: [EscrowPaymentService, ChapaAdapter, TelebirrAdapter],
})
export class EscrowPaymentModule {}
