import { Injectable, Logger } from '@nestjs/common';
import { ScanContractClausesDto } from '../dto/ai-requests.dto';
import { PROCLAMATION_1320_2024 } from '../../../common/constants/proclamation.constants';

export interface ClauseViolation {
  ruleCode: string;
  article: string;
  severity: 'CRITICAL_BLOCKER' | 'STATUTORY_WARNING';
  detectedSnippet: string;
  messageEn: string;
  messageAm: string;
}

export interface ContractComplianceReport {
  isCompliant: boolean;
  canProceedToSignature: boolean;
  totalViolations: number;
  violations: ClauseViolation[];
  statutorySummary: {
    monthlyRent: number;
    securityDeposit: number;
    maxPermittedDeposit: number;
    durationMonths: number;
  };
}

@Injectable()
export class ComplianceGuardrailService {
  private readonly logger = new Logger(ComplianceGuardrailService.name);

  /**
   * Scans draft contract terms and free-text custom clauses against Proclamation No. 1320/2024
   */
  evaluateContractCompliance(dto: ScanContractClausesDto): ContractComplianceReport {
    const violations: ClauseViolation[] = [];
    const maxPermittedDeposit = dto.monthlyRent * PROCLAMATION_1320_2024.MAX_SECURITY_DEPOSIT_MONTHS;

    // 1. Deterministic Rule Check: Security Deposit Limit (Article 8)
    if (dto.securityDeposit > maxPermittedDeposit) {
      violations.push({
        ruleCode: 'EXCESSIVE_SECURITY_DEPOSIT',
        article: 'Article 8, Proclamation No. 1320/2024',
        severity: 'CRITICAL_BLOCKER',
        detectedSnippet: `Deposit demanded: ${dto.securityDeposit} ETB (Allowed: ${maxPermittedDeposit} ETB)`,
        messageEn: `Security deposit/advance exceeds statutory maximum of 2 months' rent (${maxPermittedDeposit} ETB).`,
        messageAm: `የዋስትና ማስያዣ ወይም የቅድመ ክፍያ ከ 2 ወር ኪራይ (${maxPermittedDeposit} ብር) መብለጥ እንደማይችል በአዋጁ አንቀጽ 8 ተደንግጓል።`,
      });
    }

    // 2. Deterministic Rule Check: Minimum Lease Term Stability
    if (dto.durationMonths < 12) {
      violations.push({
        ruleCode: 'SUB_ANNUAL_LEASE_TERM',
        article: 'Article 6, Proclamation No. 1320/2024',
        severity: 'STATUTORY_WARNING',
        detectedSnippet: `Duration: ${dto.durationMonths} months`,
        messageEn: 'Lease duration is under 12 months. Standard residential leases must offer 1-year minimum stability.',
        messageAm: 'የመኖሪያ ቤት ኪራይ ውል ቢያንስ ለአንድ አመት መቆየት እንዳለበት አዋጁ ያበረታታል።',
      });
    }

    // 3. NLP / Pattern Scan of Free-Text Custom Clauses ("ተጨማሪ ውሎች")
    const text = dto.customClausesText || '';

    // A. Detect Illegal Mid-Term Rent Hikes (Violates Article 7 rent freeze)
    const rentIncreasePatterns = [
      /ኪራይ\s*(ይጨምራል|እንጨምራለን|ማሳደግ|እጨምራለሁ)/i,
      /በየ\s*\d+\s*ወሩ\s*ኪራይ/i,
      /rent\s*(increase|escalation|hike|raised)/i,
      /\b\d+%\s*(increase|ጭማሪ)/i,
    ];

    for (const pattern of rentIncreasePatterns) {
      if (pattern.test(text)) {
        violations.push({
          ruleCode: 'ILLEGAL_RENT_ESCALATION_CLAUSE',
          article: 'Article 7, Proclamation No. 1320/2024',
          severity: 'CRITICAL_BLOCKER',
          detectedSnippet: this.extractSurroundingSnippet(text, pattern),
          messageEn: 'Mid-term rent increases are illegal. Proclamation 1320/2024 freezes residential rent for the duration of active contracts.',
          messageAm: 'በውሉ ዘመን ውስጥ የኪራይ ጭማሪ ማድረግ በአዋጅ ቁጥር 1320/2016 አንቀጽ 7 በጥብቅ የተከለከለ ነው።',
        });
        break;
      }
    }

    // B. Detect Predatory Accelerated Eviction / Denial of 90-Day Notice (Article 12)
    const evictionPatterns = [
      /ያለ\s*ማስጠንቀቂያ\s*(ማስለቀቅ|ይለቃል|የማስወጣት)/i,
      /በ\s*(15|30)\s*ቀን\s*ውስጥ\s*(ይለቃል|ያስለቅቃል)/i,
      /evict(ion)?\s*(without\s*notice|immediate)/i,
      /within\s*(15|30)\s*days\s*vacate/i,
    ];

    for (const pattern of evictionPatterns) {
      if (pattern.test(text)) {
        violations.push({
          ruleCode: 'EXPEDITED_EVICTION_WAIVER',
          article: 'Article 12, Proclamation No. 1320/2024',
          severity: 'CRITICAL_BLOCKER',
          detectedSnippet: this.extractSurroundingSnippet(text, pattern),
          messageEn: 'Clauses waiving the statutory 90-day eviction notice are legally void and prohibited.',
          messageAm: 'የ 90 ቀናት ቅድመ ማስጠንቀቂያን የሚያስቀር ወይም የሚያሳጥር የውል ቃል ሕጋዊ ተቀባይነት የለውም።',
        });
        break;
      }
    }

    // C. Detect Waiver of Woreda Dispute Jurisdiction
    const jurisdictionPatterns = [
      /ፍርድ\s*ቤት\s*ወይም\s*ወረዳ\s*አይሄድም/i,
      /ወረዳ\s*አስተዳደር\s*መጠየቅ\s*አይችልም/i,
      /waives?\s*(woreda|court|tribunal)/i,
    ];

    for (const pattern of jurisdictionPatterns) {
      if (pattern.test(text)) {
        violations.push({
          ruleCode: 'TRIBUNAL_JURISDICTION_WAIVER',
          article: 'Article 15, Proclamation No. 1320/2024',
          severity: 'CRITICAL_BLOCKER',
          detectedSnippet: this.extractSurroundingSnippet(text, pattern),
          messageEn: 'Contract cannot deny either party their statutory right to dispute resolution via the Woreda Housing Committee.',
          messageAm: 'ተዋዋይ ወገኖች ቅሬታቸውን ለወረዳ የመኖሪያ ቤት አስተዳደር አቤቱታ ሰሚ አካል የማቅረብ ሕጋዊ መብታቸውን መገደብ አይቻልም።',
        });
        break;
      }
    }

    const hasCriticalBlockers = violations.some((v) => v.severity === 'CRITICAL_BLOCKER');

    return {
      isCompliant: violations.length === 0,
      canProceedToSignature: !hasCriticalBlockers,
      totalViolations: violations.length,
      violations,
      statutorySummary: {
        monthlyRent: dto.monthlyRent,
        securityDeposit: dto.securityDeposit,
        maxPermittedDeposit,
        durationMonths: dto.durationMonths,
      },
    };
  }

  private extractSurroundingSnippet(fullText: string, regex: RegExp): string {
    const match = fullText.match(regex);
    if (!match || match.index === undefined) return fullText.substring(0, 80);
    const start = Math.max(0, match.index - 30);
    const end = Math.min(fullText.length, match.index + match[0].length + 30);
    return `"...${fullText.substring(start, end).trim()}..."`;
  }
}
