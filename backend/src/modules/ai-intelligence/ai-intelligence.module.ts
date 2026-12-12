import { Module } from '@nestjs/common';
import { AiIntelligenceController } from './ai-intelligence.controller';
import { GeezPhoneticMatcherService } from './services/geez-phonetic-matcher.service';
import { KartaOcrService } from './services/karta-ocr.service';
import { ComplianceGuardrailService } from './services/compliance-guardrail.service';
import { MarketAnomalyService } from './services/market-anomaly.service';
import { VoiceDisputeTriageService } from './services/voice-dispute-triage.service';

@Module({
  controllers: [AiIntelligenceController],
  providers: [
    GeezPhoneticMatcherService,
    KartaOcrService,
    ComplianceGuardrailService,
    MarketAnomalyService,
    VoiceDisputeTriageService,
  ],
  exports: [
    GeezPhoneticMatcherService,
    KartaOcrService,
    ComplianceGuardrailService,
    MarketAnomalyService,
    VoiceDisputeTriageService,
  ],
})
export class AiIntelligenceModule {}
