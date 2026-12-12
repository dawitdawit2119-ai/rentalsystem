# Strategic AI Architecture & Implementation Plan
## Ethiopian Digital Rental Contract & Escrow Platform
### Compliant with Rent Control Proclamation No. 1320/2024 & Data Protection Proclamation No. 1321/2024

---

## Executive Summary
This document specifies the architecture, legal justification, technical design, and phased rollout for five specialized AI systems designed to address structural bottlenecks in Ethiopia's real estate ecosystem. 

Rather than generic generative AI, these systems serve as **statutory automation engines** that directly empower **Woreda Administrative Bodies**, the **Ministry of Revenues (MOR)**, and everyday citizens.

```
                    ┌────────────────────────────────────────────────────────┐
                    │               PROCLAMATION COMPLIANCE HUB              │
                    └────────────────────────────────────────────────────────┘
                                                 │
         ┌────────────────────────┬──────────────┴─────────────┬────────────────────────┐
         │                        │                            │                        │
         ▼                        ▼                            ▼                        ▼
┌──────────────────┐    ┌──────────────────┐         ┌──────────────────┐     ┌──────────────────┐
│  1. KARTA OCR    │    │ 2. CLAUSE GUARD  │         │ 3. ANOMALY ML    │     │ 4. VOICE TRIAGE  │
│  Amharic Title   │    │ Proclamation     │         │ Anti-Side-Deal & │     │ Speech-to-Docket │
│  Deed + Fayda    │    │ Contract NLP     │         │ Tax Evasion ML   │     │ Woreda Triage    │
└──────────────────┘    └──────────────────┘         └──────────────────┘     └──────────────────┘
         │                        │                            │                        │
         └────────────────────────┴──────────────┬─────────────┴────────────────────────┘
                                                 ▼
                                ┌──────────────────────────────────┐
                                │ 5. SOVEREIGN VISION FRAUD ENGINE │
                                │ In-Country ID Security (Proc.    │
                                │ No. 1321/2024 Data Sovereignty)  │
                                └──────────────────────────────────┘
```

---

## Feature 1: Amharic Title Deed OCR (The "Karta" Verifier)

### 1. The Real-World Friction
Without direct, synchronous API access to the municipal cadastre database, landlords must upload physical paper title deeds (*ካርታ*). Manual inspection by municipal clerks causes an administrative bottleneck that undermines the 30-day registration window mandated by Proclamation No. 1320/2024.

### 2. The AI Architecture
- **Document Preprocessing:** Perspective correction, deskewing, binarization, and adaptive thresholding to clean mobile camera photos.
- **OCR Engine:** Fine-tuned `Surya OCR` / `PaddleOCR` with Ge'ez script weights, optimized for standard Addis Ababa City Administration Cadastre templates.
- **Ge'ez Phonetic Matcher:** Solves Ethiopic homophone orthographic variations between Cadastre records and Fayda National ID:
  - Equivalence classes: `[ሀ, ሐ, ኀ]`, `[ሰ, ሠ]`, `[አ, ዐ]`, `[ጸ, ፀ]`.
  - Normalized Levenshtein and Jaro-Winkler distance threshold ($\ge 0.88$).

```mermaid
flowchart LR
    Upload["Upload Title Deed Photo (ካርታ)"] --> Preprocess["Deskew & Contrast Normalization"]
    Preprocess --> OCR["Amharic Ge'ez OCR Engine"]
    OCR --> Extract["Extracted Fields:<br/>• Owner Name (ባለይዞታ)<br/>• Parcel ID (የቦታ ቁጥር)<br/>• Area m² (ስፋት)"]
    Extract --> Fuzzy["Ge'ez Phonetic Matcher"]
    Fayda["Fayda eKYC Verified Name"] --> Fuzzy
    Fuzzy --> Decision{"Match Score >= 88%?"}
    Decision -- Yes --> AutoApprove["Instant Property Verification"]
    Decision -- No --> FlagClerk["Escalate to Woreda Clerk Review"]
```

### 3. Schema Integration
```typescript
interface KartaOcrResult {
  parcelId: string;
  subcity: string;
  woreda: string;
  deedHolderNameAmharic: string;
  faydaVerifiedNameAmharic: string;
  phoneticSimilarityScore: number; // 0.0 - 1.0
  autoApproved: boolean;
  rawExtractedText: string;
  confidence: number;
}
```

---

## Feature 2: Proclamation Compliance Engine (The Legal Guardrail)

### 1. The Real-World Friction
Landlords frequently attempt to introduce illegal terms into custom lease annexes (*ተጨማሪ ውሎች*), such as:
- Demanding 6–12 months advance rent (violating **Article 8**, which strictly caps deposits/advance at 2 months).
- Waiving tenant recourse to the Woreda administrative dispute committee.
- Restricting statutory 90-day eviction notice periods.

### 2. The AI Architecture
- **Two-Tier Engine:**
  - **Tier 1 (Deterministic Rules):** Validates financial and temporal numbers (Rent, Security Deposit, Term Duration) in milliseconds with zero LLM hallucination risk.
  - **Tier 2 (NLP Legal Scanner):** An instruction-tuned Small Language Model (SLM, e.g., `Llama-3.2-3B` quantized) fine-tuned on Ethiopian Civil Code (Articles 2896–3000) and Proclamation No. 1320/2024 to scan unformatted free-text clauses.

```json
{
  "compliance_status": "REJECTED_NON_COMPLIANT",
  "violations": [
    {
      "clause_text": "ተከራይ በማንኛውም ምክንያት ውሉን ካቋረጠ የ 6 ወር ኪራይ ቅጣት ይከፍላል።",
      "proclamation_article": "Article 8, Proclamation No. 1320/2024",
      "severity": "CRITICAL_BLOCKER",
      "remediation_en": "Advance rent and security deposit cannot exceed 2 months agreed rent.",
      "remediation_am": "የዋስትና ማስያዣ ወይም የቅድመ ክፍያ ከ 2 ወር ኪራይ መብለጥ እንደማይችል በአዋጅ ተደንግጓል።"
    }
  ]
}
```

---

## Feature 3: Predictive Market Anomaly Detection (Anti-Side-Deal System)

### 1. The Real-World Friction
Landlords and tenants frequently collude to register artificially low rents (e.g., declaring 8,000 ETB on paper while exchanging 30,000 ETB in cash) to evade:
1. Progressive Rental Income Tax (15%–35% collected by the Ministry of Revenues).
2. Municipal contract registration fees.
3. Platform escrow fees.

### 2. The AI Architecture
- **Model:** Isolation Forest and Gradient Boosted Regressor trained on anonymized, verified Woreda-level rental transactions.
- **Input Features:** Sub-City, Woreda, Property Type, Number of Bedrooms, Floor Area ($m^2$), Construction Type, Furnishing Status.
- **Risk Scoring:** Computes the deviation $Z$-score against the rolling 90-day median for the specific neighborhood.

$$\text{Tax Evasion Risk Ratio} = \frac{\text{Declared Monthly Rent}}{\text{Neighborhood Median Forecast}}$$

```
Ratio < 0.40  ──> [CRITICAL ANOMALY]: Flagged for Woreda Physical Inspection & Tax Audit
0.40 - 0.70   ──> [MODERATE DEVIATION]: Warning banner displayed on Woreda Clerk review screen
0.70 - 1.30   ──> [STANDARD COMPLIANT]: Standard automated clearing
Ratio > 1.30  ──> [HIGH RENT CHECK]: Validates statutory rent increase freeze compliance
```

---

## Feature 4: Amharic Voice-to-Text Dispute Triage

### 1. The Real-World Friction
Proclamation No. 1320/2024 moves residential lease disputes away from courts and into **Woreda First-Instance Administrative Committees**. Most tenants and informal landlords prefer sending voice notes rather than typing structured formal legal complaints on mobile devices.

### 2. The AI Architecture
- **Voice Ingestion:** In-app audio capture via Flutter (`.m4a` / `.opus` compressed).
- **Speech-to-Text:** Self-hosted `Whisper-Large-v3-Turbo` fine-tuned on Ethiopian accented English and colloquial Amharic.
- **Docket Structuring Agent:** Extracts facts, dates, monetary claims, and classifies into statutory categories:
  - Category A: Unlawful Rent Escalation (Article 7).
  - Category B: Unlawful Eviction / Denial of Utilities (Article 12).
  - Category C: Deposit Withholding Without Just Cause (Article 8).
  - Category D: Property Neglect / Structural Breach.

```json
{
  "docket_id": "DISP-2026-BOL-0034",
  "dispute_category": "UNLAWFUL_EVICTION_ATTEMPT",
  "urgency_level": "HIGH",
  "complainant": "Tenant (ተከራይ)",
  "respondent": "Landlord (አከራይ)",
  "incident_date": "2026-11-14",
  "claimed_amount_etb": 0,
  "summary_amharic": "አከራይ የ 15 ቀን የቃል ማስጠንቀቂያ በመስጠት የውሃ እና መብራት አገልግሎት አቋርጠዋል በማለት ተከራይ አቤቱታ አቅርቧል።",
  "statutory_basis": "አዋጅ ቁጥር 1320/2024 አንቀጽ 12 (የመብራትና ውሀ መሠረተ ልማት ማቋረጥ በሕግ የተከለከለ ነው)",
  "suggested_woreda_action": "Issue formal summons to Landlord and order immediate utility restoration."
}
```

---

## Feature 5: Sovereign Identity Fraud Detection (On-Premise Vision)

### 1. The Legal Mandate: Proclamation No. 1321/2024
The **Personal Data Protection Proclamation No. 1321/2024** and INSA regulations prohibit the unauthorized cross-border export of Ethiopian citizens' national biometric records, Kebele ID scans, and passport photos to foreign cloud infrastructure.

### 2. The AI Architecture
- **Deployment Target:** Hosted locally within Ethiopia on sovereign cloud infrastructure (e.g., **Ethio Telecom Cloud**, **Raxio Data Center**, or on-premise municipal racks).
- **Vision Model:** Open-weight `Qwen2-VL-7B` or `Llama-3.2-Vision` served via `vLLM` on local GPU instances.
- **Document Forensics:**
  1. **Tampering & Splicing:** ELA (Error Level Analysis) detecting photo substitution on Kebele cards.
  2. **Font & Alignment Analysis:** Detects font discrepancies where names or house numbers were superimposed.
  3. **Official Seal Continuity:** Verifies that physical circular municipal stamps continuously overlap the photo border without digital cutoff.

---

## Phased Implementation Roadmap

| Phase | Duration | Scope | Deliverables |
| :--- | :---: | :--- | :--- |
| **Phase A** | Sprint 1 | **Deterministic Guardrails & Karta OCR** | • Regex & rule-based Proclamation validator<br/>• Surya Amharic OCR microservice with Ge'ez fuzzy matcher |
| **Phase B** | Sprint 2 | **Predictive Rent Anomaly Detection** | • Sub-city/Woreda median pricing database<br/>• Isolation Forest anomaly scoring in NestJS |
| **Phase C** | Sprint 3 | **Voice Dispute Triage Pipeline** | • Flutter voice recording component<br/>• Whisper Amharic STT + structured docket generator |
| **Phase D** | Sprint 4 | **Sovereign Vision Deployment** | • Local Docker container running on Ethio Telecom Cloud<br/>• Kebele & Passport fraud detector |

---

## Technical Specifications & Integration Endpoints

```
POST   /api/v1/ai/karta-ocr              -> Processes title deed photo & verifies owner
POST   /api/v1/ai/validate-clauses       -> Scans custom lease text against Proclamation 1320/2024
GET    /api/v1/ai/market-price-index     -> Returns neighborhood median rent & anomaly scores
POST   /api/v1/ai/dispute-voice-triage   -> Transcribes Amharic voice note into legal docket
POST   /api/v1/ai/inspect-id-document    -> On-premise document forensic analysis
```
