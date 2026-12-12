import { Module } from '@nestjs/common';
import { WoredaPortalService } from './woreda-portal.service';
import { WoredaPortalController } from './woreda-portal.controller';
import { PdfGenerationModule } from '../pdf-generation/pdf-generation.module';

@Module({
  imports: [PdfGenerationModule],
  controllers: [WoredaPortalController],
  providers: [WoredaPortalService],
  exports: [WoredaPortalService],
})
export class WoredaPortalModule {}
