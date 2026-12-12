import { Module } from '@nestjs/common';
import { ContractService } from './contract.service';
import { ContractController } from './contract.controller';
import { FaydaIntegrationModule } from '../fayda-integration/fayda-integration.module';
import { PdfGenerationModule } from '../pdf-generation/pdf-generation.module';
import { EscrowPaymentModule } from '../escrow-payment/escrow-payment.module';

@Module({
  imports: [FaydaIntegrationModule, PdfGenerationModule, EscrowPaymentModule],
  controllers: [ContractController],
  providers: [ContractService],
  exports: [ContractService],
})
export class ContractModule {}
