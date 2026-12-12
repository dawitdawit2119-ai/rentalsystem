/**
 * Proclamation No. 1320/2024 Constants and Statutory Rules
 * Federal Democratic Republic of Ethiopia: Residential & Commercial Rent Control and Registration Proclamation
 */

export const PROCLAMATION_1320_2024 = {
  PROCLAMATION_NUMBER: '1320/2024',
  TITLE_EN: 'Residential and Commercial Lease Registration and Rent Control Proclamation',
  TITLE_AM: 'የመኖሪያ እና የንግድ ቤት ኪራይ ምዝገባ እና ቁጥጥር አዋጅ ቁጥር 1320/2016',
  
  /**
   * Mandatory Registration Deadline:
   * Article 4 / Article 6: Every rental contract executed between a lessor and lessee
   * must be submitted and registered with the designated Woreda Administration within
   * exactly 30 calendar days from the date of contract execution (signing).
   */
  REGISTRATION_DEADLINE_DAYS: 30,

  /**
   * Security Deposit Limitation:
   * Article 8: Lessors are strictly prohibited from demanding a security deposit
   * exceeding two (2) months of the agreed monthly rent amount.
   */
  MAX_SECURITY_DEPOSIT_MONTHS: 2,

  /**
   * Eviction and Termination Notice:
   * Under standard circumstances, a lessor must provide at least 90 calendar days
   * (3 months) advance written notice before initiating eviction or termination,
   * subject to statutory permitted grounds.
   */
  EVICTION_NOTICE_DAYS: 90,

  /**
   * Platform Escrow Processing Fee:
   * Regulated platform operational charge (between 2.0% and 3.0%).
   */
  ESCROW_PLATFORM_FEE_DEFAULT_PERCENT: 2.5,
  ESCROW_PLATFORM_FEE_MIN_PERCENT: 2.0,
  ESCROW_PLATFORM_FEE_MAX_PERCENT: 3.0,

  /**
   * Legal Jurisdiction:
   * Local government body responsible for registration, records, and primary dispute conciliation.
   */
  REGISTRATION_AUTHORITY_EN: 'Subcity & Woreda Housing Administration Bureau',
  REGISTRATION_AUTHORITY_AM: 'የክፍለ ከተማ እና የወረዳ የመኖሪያ ቤት አስተዳደርና ምዝገባ ጽ/ቤት',

  /**
   * Grace Period before late penalties or voidability assessments begin
   */
  OVERDUE_ALERT_THRESHOLD_DAYS: 7, // Alert landlord/tenant 7 days before deadline

  /**
   * Standard currency
   */
  DEFAULT_CURRENCY: 'ETB',
};
