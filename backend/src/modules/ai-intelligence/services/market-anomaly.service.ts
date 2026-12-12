import { Injectable, Logger } from '@nestjs/common';
import { AssessMarketRentAnomalyDto } from '../dto/ai-requests.dto';

export interface MarketAnomalyAssessment {
  declaredMonthlyRent: number;
  expectedMedianRent: number;
  pricePerSquareMeter: number;
  neighborhoodMedianPerSqm: number;
  deviationPercentage: number;
  riskCategory: 'CRITICAL_TAX_EVASION_ANOMALY' | 'MODERATE_PRICE_DEVIATION' | 'COMPLIANT_MARKET_STANDARD';
  flaggedForWoredaAudit: boolean;
  estimatedMonthlyTaxLossETB: number;
  woredaAuditRecommendation: string;
}

@Injectable()
export class MarketAnomalyService {
  private readonly logger = new Logger(MarketAnomalyService.name);

  /**
   * Verified baseline rental price index per square meter (in ETB) across Addis Ababa Sub-Cities.
   * Calibrated against current Addis Ababa Housing Agency market statistics.
   */
  private readonly subCityBasePerSqm: Record<string, number> = {
    BOLE: 380,        // High commercial & expat residential density
    KIRKOS: 340,      // Central administrative & business district
    YEKA: 280,        // Standard residential & embassies (CMC, Ayat, Signal)
    ARADA: 290,       // Historic city center (Piazza, 4 Kilo)
    LIDETA: 260,      // Mixed residential and commercial
    GULELE: 210,      // Northern residential
    NIFAS_SILK: 250,  // Saris, Gotera, Lebu industrial & residential
    KOLFE: 180,       // Western suburbs
    ADDIS_KETEMA: 270,// Merkato trading zone
    AKAKY_KALITI: 160,// Industrial & transport logistics zone
    LEMI_KURA: 230,   // Rapid expansion zone (Ayat 2, Summit, Tafo corridor)
  };

  /**
   * Assesses whether declared contract rent represents an illicit side-deal to evade taxes or fees
   */
  assessRentAnomaly(dto: AssessMarketRentAnomalyDto): MarketAnomalyAssessment {
    const cleanSubcity = dto.subCity.trim().toUpperCase().replace(/[^A-Z]/g, '');
    const basePerSqm = this.subCityBasePerSqm[cleanSubcity] || 250; // Fallback baseline

    // Bedroom premium multiplier
    const bedroomMultiplier = 1.0 + Math.max(0, dto.bedrooms - 1) * 0.18;
    const neighborhoodMedianPerSqm = Number((basePerSqm * bedroomMultiplier).toFixed(2));

    // Expected benchmark rent for this property size
    const expectedMedianRent = Math.round(dto.areaSquareMeters * neighborhoodMedianPerSqm);
    const declaredPerSqm = Number((dto.declaredMonthlyRent / dto.areaSquareMeters).toFixed(2));

    // Deviation calculation
    const deviationRatio = dto.declaredMonthlyRent / expectedMedianRent;
    const deviationPercentage = Number(((deviationRatio - 1) * 100).toFixed(1));

    let riskCategory: MarketAnomalyAssessment['riskCategory'];
    let flaggedForWoredaAudit = false;
    let estimatedMonthlyTaxLossETB = 0;
    let woredaAuditRecommendation = '';

    if (deviationRatio < 0.40) {
      riskCategory = 'CRITICAL_TAX_EVASION_ANOMALY';
      flaggedForWoredaAudit = true;
      // Progressive rental income tax conservative estimate at 20%
      estimatedMonthlyTaxLossETB = Math.round((expectedMedianRent - dto.declaredMonthlyRent) * 0.20);
      woredaAuditRecommendation =
        `Declared rent is ${Math.abs(deviationPercentage)}% below the ${dto.subCity} ${dto.woreda} benchmark. High likelihood of undeclared cash side-deal. Recommend dispatching Woreda inspector prior to final seal ratification.`;
    } else if (deviationRatio < 0.70) {
      riskCategory = 'MODERATE_PRICE_DEVIATION';
      flaggedForWoredaAudit = false;
      estimatedMonthlyTaxLossETB = Math.round((expectedMedianRent - dto.declaredMonthlyRent) * 0.15);
      woredaAuditRecommendation =
        `Declared rent is moderately below neighborhood average (${Math.abs(deviationPercentage)}%). May reflect older construction or family concessions. Standard registry clearance permitted.`;
    } else {
      riskCategory = 'COMPLIANT_MARKET_STANDARD';
      flaggedForWoredaAudit = false;
      estimatedMonthlyTaxLossETB = 0;
      woredaAuditRecommendation =
        'Declared rent is consistent with prevailing municipal valuation indexes. Cleared for automated processing.';
    }

    return {
      declaredMonthlyRent: dto.declaredMonthlyRent,
      expectedMedianRent,
      pricePerSquareMeter: declaredPerSqm,
      neighborhoodMedianPerSqm,
      deviationPercentage,
      riskCategory,
      flaggedForWoredaAudit,
      estimatedMonthlyTaxLossETB,
      woredaAuditRecommendation,
    };
  }
}
