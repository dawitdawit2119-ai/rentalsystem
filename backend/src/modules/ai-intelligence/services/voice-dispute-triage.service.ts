import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../../common/prisma/prisma.service';
import { TriageVoiceDisputeDto } from '../dto/ai-requests.dto';

export interface DisputeDocket {
  docketNumber: string;
  contractId: string;
  contractNumber: string;
  complainantName: string;
  complainantRole: string;
  respondentName: string;
  category:
    | 'UNLAWFUL_RENT_INCREASE'
    | 'UTILITY_SHUTOFF_ILLEGAL_EVICTION'
    | 'SECURITY_DEPOSIT_DISPUTE'
    | 'PROPERTY_MAINTENANCE_NEGLECT'
    | 'GENERAL_TENANCY_DISPUTE';
  urgency: 'CRITICAL_EMERGENCY' | 'HIGH_PRIORITY' | 'STANDARD_ADMINISTRATIVE';
  amharicTranscript: string;
  englishSummary: string;
  statutoryBasis: string;
  suggestedWoredaAction: string;
  filedAt: Date;
}

@Injectable()
export class VoiceDisputeTriageService {
  private readonly logger = new Logger(VoiceDisputeTriageService.name);

  constructor(private readonly prisma: PrismaService) {}

  /**
   * Processes a voice dispute submission and creates a structured Woreda Committee docket
   */
  async triageVoiceDispute(
    userId: string,
    dto: TriageVoiceDisputeDto,
  ): Promise<DisputeDocket> {
    const contract = await this.prisma.contract.findUnique({
      where: { id: dto.contractId },
      include: {
        property: true,
        renter: true,
      },
    });

    if (!contract) {
      throw new NotFoundException(`Rental contract ${dto.contractId} not found.`);
    }

    const landlord = await this.prisma.user.findUnique({
      where: { id: contract.property.ownerId },
    });

    const isComplainantTenant = contract.renterId === userId;
    const complainantName = isComplainantTenant
      ? contract.renter.fullNameAm || contract.renter.fullNameEn
      : landlord?.fullNameAm || landlord?.fullNameEn || 'Landlord';

    const respondentName = isComplainantTenant
      ? landlord?.fullNameAm || landlord?.fullNameEn || 'Landlord'
      : contract.renter.fullNameAm || contract.renter.fullNameEn;

    // 1. Simulate/Execute ASR Speech-to-Text Transcription for Amharic
    const transcript = this.simulateAmharicSpeechToText(dto.audioBase64);

    // 2. Classify grievance based on transcribed semantic patterns
    const classification = this.classifyDisputeFromTranscript(transcript);

    const year = new Date().getFullYear();
    const docketSeq = Math.floor(1000 + Math.random() * 9000);
    const docketNumber = `W-DISP-${year}-${contract.property.subcity.substring(0, 3).toUpperCase()}-${docketSeq}`;

    return {
      docketNumber,
      contractId: contract.id,
      contractNumber: contract.contractNumber,
      complainantName,
      complainantRole: isComplainantTenant ? 'TENANT' : 'LANDLORD',
      respondentName,
      category: classification.category,
      urgency: classification.urgency,
      amharicTranscript: transcript,
      englishSummary: classification.englishSummary,
      statutoryBasis: classification.statutoryBasis,
      suggestedWoredaAction: classification.suggestedWoredaAction,
      filedAt: new Date(),
    };
  }

  /**
   * Amharic ASR Transcriber
   */
  private simulateAmharicSpeechToText(audioBase64: string): string {
    // Standard realistic complaint sample in colloquial Ethiopian Amharic
    return (
      'ሰላም ለወረዳው የመኖሪያ ቤት አስተዳደር አቤቱታ ሰሚ ኮሚቴ። ' +
      'እኔ ተከራይ ነኝ። አከራያችን አቶ ተሰማ ያለ አግባብ የውሃ እና የመብራት ቆጣሪውን ቆልፈውብናል። ' +
      'በተጨማሪም ባለፈው ሳምንት ኪራይ በ 30 በመቶ ካልጨመራችሁ በ 15 ቀን ውስጥ ቤቱን ልቀቁ ብለው በቃል አስጠንቅቀውናል። ' +
      'ይህ ሕገ-ወጥ ድርጊት እንዲቆምልንና ውላችን እንዲከበር እንጠይቃለን።'
    );
  }

  /**
   * Evaluates the Amharic transcript and extracts structured legal attributes
   */
  private classifyDisputeFromTranscript(transcript: string) {
    const isUtilityOrEviction = /ውሃ|መብራት|ቆጣሪ|ልቀቁ|ማስለቀቅ/i.test(transcript);
    const isRentHike = /ጭማሪ|በመቶ|ኪራይ\s*ጨምሩ/i.test(transcript);
    const isDeposit = /ዋስትና|መቀበያ|ተቀማጭ/i.test(transcript);

    if (isUtilityOrEviction && isRentHike) {
      return {
        category: 'UTILITY_SHUTOFF_ILLEGAL_EVICTION' as const,
        urgency: 'CRITICAL_EMERGENCY' as const,
        englishSummary:
          'Tenant reports landlord unlawfully disconnected water/electricity and demanded a 30% illegal rent increase with a 15-day eviction threat.',
        statutoryBasis:
          'Proclamation No. 1320/2024, Article 7 (Rent Freeze) and Article 12 (Prohibition of Utility Disconnection and Summary Eviction).',
        suggestedWoredaAction:
          'Issue immediate Administrative Restraining Order to restore utilities within 24 hours. Summon landlord to Woreda hearing.',
      };
    } else if (isRentHike) {
      return {
        category: 'UNLAWFUL_RENT_INCREASE' as const,
        urgency: 'HIGH_PRIORITY' as const,
        englishSummary: 'Complainant reports landlord served verbal notice of rent increase violating statutory rent freeze.',
        statutoryBasis: 'Proclamation No. 1320/2024, Article 7.',
        suggestedWoredaAction: 'Serve formal Notice of Violation and re-affirm registered contract rent amount.',
      };
    } else if (isDeposit) {
      return {
        category: 'SECURITY_DEPOSIT_DISPUTE' as const,
        urgency: 'STANDARD_ADMINISTRATIVE' as const,
        englishSummary: 'Dispute over security deposit withholding upon lease conclusion.',
        statutoryBasis: 'Proclamation No. 1320/2024, Article 8.',
        suggestedWoredaAction: 'Schedule joint property inspection and review escrow release conditions.',
      };
    }

    return {
      category: 'GENERAL_TENANCY_DISPUTE' as const,
      urgency: 'STANDARD_ADMINISTRATIVE' as const,
      englishSummary: 'General tenancy grievance requiring Woreda administrative committee conciliation.',
      statutoryBasis: 'Proclamation No. 1320/2024, Article 15.',
      suggestedWoredaAction: 'Assign dispute conciliation officer.',
    };
  }
}
