/// Legal constants and statutory constraints defined by the Federal Democratic
/// Republic of Ethiopia: Residential and Commercial Lease Registration and Rent Control
/// Proclamation No. 1320/2024 (የመኖሪያ እና የንግድ ቤት ኪራይ ምዝገባ እና ቁጥጥር አዋጅ ቁጥር 1320/2016).
class ProclamationConstants {
  ProclamationConstants._();

  static const String proclamationNumber = '1320/2024';
  static const String proclamationYearAmharic = '1320/2016';
  static const String titleEn =
      'Residential and Commercial Lease Registration and Rent Control Proclamation No. 1320/2024';
  static const String titleAm =
      'የመኖሪያ እና የንግድ ቤት ኪራይ ምዝገባ እና ቁጥጥር አዋጅ ቁጥር 1320/2016';

  /// Article 4 / 6: Every rental contract executed between a lessor and lessee
  /// must be registered with the local Woreda Municipal Administration within
  /// exactly 30 calendar days of contract execution.
  static const int registrationDeadlineDays = 30;

  /// Article 8: Lessors are strictly prohibited from demanding a security
  /// deposit exceeding two (2) months of the agreed monthly rent amount.
  static const int maxSecurityDepositMonths = 2;

  /// Standard legal advance notice required before any eviction or lease non-renewal.
  static const int minEvictionNoticeDays = 90;

  /// Escrow fee regulation: standard 2.5% platform escrow transaction fee.
  static const double defaultEscrowFeePercent = 2.5;

  /// Authority responsible for municipal registration in Addis Ababa and regional cities.
  static const String registrationAuthorityEn =
      'Subcity & Woreda Housing Administration Bureau';
  static const String registrationAuthorityAm =
      'የክፍለ ከተማ እና የወረዳ የመኖሪያ ቤት አስተዳደርና ምዝገባ ጽ/ቤት';

  /// Standard currency code for Ethiopian Birr
  static const String currency = 'ETB';
  static const String currencySymbol = 'Br';

  /// Fayda National ID specifications: exactly 12 digits
  static const int faydaFinLength = 12;

  /// 6-digit OTP code sent via Fayda identity verification
  static const int otpLength = 6;
  static const int otpTimeoutSeconds = 120;

  /// Regex pattern for validating 12 digits
  static final RegExp finRegex = RegExp(r'^\d{12}$');

  /// Helper to format raw 12-digit string into XXXX-XXXX-XXXX display format
  static String formatFinDisplay(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length <= 4) return cleaned;
    if (cleaned.length <= 8) {
      return '${cleaned.substring(0, 4)}-${cleaned.substring(4)}';
    }
    final end = cleaned.length > 12 ? 12 : cleaned.length;
    return '${cleaned.substring(0, 4)}-${cleaned.substring(4, 8)}-${cleaned.substring(8, end)}';
  }
}
