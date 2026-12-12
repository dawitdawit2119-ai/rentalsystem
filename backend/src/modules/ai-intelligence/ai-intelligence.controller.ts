import {
  Controller,
  Post,
  Body,
  UseGuards,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { KartaOcrService } from './services/karta-ocr.service';
import { ComplianceGuardrailService } from './services/compliance-guardrail.service';
import { MarketAnomalyService } from './services/market-anomaly.service';
import { VoiceDisputeTriageService } from './services/voice-dispute-triage.service';
import {
  VerifyKartaDeedDto,
  ScanContractClausesDto,
  AssessMarketRentAnomalyDto,
  TriageVoiceDisputeDto,
} from './dto/ai-requests.dto';

@ApiTags('AI Statutory Intelligence')
@Controller('ai')
export class AiIntelligenceController {
  constructor(
    private readonly kartaOcrService: KartaOcrService,
    private readonly complianceService: ComplianceGuardrailService,
    private readonly anomalyService: MarketAnomalyService,
    private readonly disputeService: VoiceDisputeTriageService,
  ) {}

  @Post('karta-ocr')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Amharic Title Deed OCR & Fayda Phonetic Verification',
    description:
      'Extracts owner name, parcel ID, and area from physical Title Deed photo and runs Ge\'ez phonetic matching against the authenticated user\'s Fayda National ID.',
  })
  async verifyKarta(
    @CurrentUser('id') userId: string,
    @Body() dto: VerifyKartaDeedDto,
  ) {
    return this.kartaOcrService.verifyTitleDeed(userId, dto);
  }

  @Post('validate-clauses')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Proclamation No. 1320/2024 Contract Clause Guardrail',
    description:
      'Evaluates lease parameters (security deposit, term) and free-text custom clauses against mandatory statutory limits.',
  })
  async validateClauses(@Body() dto: ScanContractClausesDto) {
    return this.complianceService.evaluateContractCompliance(dto);
  }

  @Post('market-price-index')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Predictive Market Rent Anomaly & Anti-Side-Deal Detector',
    description:
      'Compares declared contract rent with neighborhood median values across Addis Ababa to flag potential tax evasion or undeclared cash side-deals.',
  })
  async assessMarketAnomaly(@Body() dto: AssessMarketRentAnomalyDto) {
    return this.anomalyService.assessRentAnomaly(dto);
  }

  @Post('dispute-voice-triage')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Amharic Voice Note Dispute Triage & Docket Generator',
    description:
      'Transcribes voice grievances, classifies statutory violations, and prepares an actionable structured ticket for the Woreda Housing Administrative Committee.',
  })
  async triageVoiceDispute(
    @CurrentUser('id') userId: string,
    @Body() dto: TriageVoiceDisputeDto,
  ) {
    return this.disputeService.triageVoiceDispute(userId, dto);
  }
}
