import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { FaydaCryptoService } from './fayda-crypto.service';
import { FaydaClientService } from './fayda-client.service';

@Module({
  imports: [ConfigModule],
  providers: [FaydaCryptoService, FaydaClientService],
  exports: [FaydaCryptoService, FaydaClientService],
})
export class FaydaIntegrationModule {}
