import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { QrCodeService } from './qr-code.service';
import { LeasePdfService } from './lease-pdf.service';

@Module({
  imports: [ConfigModule],
  providers: [QrCodeService, LeasePdfService],
  exports: [QrCodeService, LeasePdfService],
})
export class PdfGenerationModule {}
