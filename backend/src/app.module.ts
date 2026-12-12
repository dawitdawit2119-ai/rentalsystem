import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { PrismaModule } from './common/prisma/prisma.module';
import { FaydaIntegrationModule } from './modules/fayda-integration/fayda-integration.module';
import { AuthModule } from './modules/auth/auth.module';
import { EscrowPaymentModule } from './modules/escrow-payment/escrow-payment.module';
import { PdfGenerationModule } from './modules/pdf-generation/pdf-generation.module';
import { ContractModule } from './modules/contract/contract.module';
import { WoredaPortalModule } from './modules/woreda-portal/woreda-portal.module';
import { AiIntelligenceModule } from './modules/ai-intelligence/ai-intelligence.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: ['.env', '.env.local', '.env.example'],
    }),
    PrismaModule,
    FaydaIntegrationModule,
    AuthModule,
    EscrowPaymentModule,
    PdfGenerationModule,
    ContractModule,
    WoredaPortalModule,
    AiIntelligenceModule,
  ],
})
export class AppModule {}
