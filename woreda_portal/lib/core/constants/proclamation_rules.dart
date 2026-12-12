/// Legal constants and rules defined under Ethiopia's Rent Control Proclamation No. 1320/2024
class ProclamationRules {
  ProclamationRules._();

  /// Mandatory statutory registration deadline in calendar days from execution
  static const int statutoryDeadlineDays = 30;

  /// Warning threshold in days elapsed when the portal highlights Near-Breach status
  static const int nearBreachWarningThresholdDays = 21;

  /// Critical threshold in days elapsed requiring immediate municipal clerk action
  static const int criticalThresholdDays = 26;

  /// Maximum permitted rent increase percentage per annum under statutory rent control
  /// (Baseline: Rent freeze or capped at 10% maximum annual hike)
  static const double maxAllowableRentIncreasePercentage = 10.0;

  /// Maximum security deposit allowed under standard residential leases (in months of rent)
  static const int maxSecurityDepositMonths = 2;

  /// Minimum statutory termination notice period in days
  static const int minStatutoryTerminationNoticeDays = 60;

  /// Required statutory verification checklist items for municipal seal issuance
  static const List<String> mandatoryVerificationItems = [
    'Title Deed Carta verified against Sub-City Cadastre & Land Holding Registry',
    'Landlord National Fayda FIN verified with authenticated cryptographic session',
    'Tenant National Fayda FIN verified with authenticated cryptographic session',
    'Monthly rental amount validated within Proclamation 1320/2024 allowable cap',
    'Statutory 60-day notice clause explicitly incorporated into tenancy agreement',
    'Security deposit validated within maximum statutory limit (<= 2 months)',
    'Property parcel free of court injunctions or municipal encumbrance locks',
  ];
}
