/// Addis Ababa Municipal Sub-Cities and Woredas
/// Used for jurisdictional boundary enforcement under Proclamation No. 1320/2024
class JurisdictionConstants {
  JurisdictionConstants._();

  static const String federalAdministration = 'Federal Democratic Republic of Ethiopia';
  static const String cityAdministration = 'Addis Ababa City Administration';
  static const String ministry = 'Ministry of Urban and Infrastructure';
  static const String proclamationNumber = 'Proclamation No. 1320/2024';
  static const String proclamationTitle = 'Residential & Commercial Tenancy Registration & Rent Control Proclamation';

  static const Map<String, List<String>> subCitiesAndWoredas = {
    'Bole': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
      'Woreda 11', 'Woreda 12', 'Woreda 13', 'Woreda 14',
    ],
    'Kirkos': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
      'Woreda 11',
    ],
    'Yeka': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
      'Woreda 11', 'Woreda 12', 'Woreda 13',
    ],
    'Arada': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
    ],
    'Lideta': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
    ],
    'Nifas Silk-Lafto': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
      'Woreda 11', 'Woreda 12', 'Woreda 13', 'Woreda 14', 'Woreda 15',
    ],
    'Kolfe Keranio': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
      'Woreda 11', 'Woreda 12', 'Woreda 13', 'Woreda 14', 'Woreda 15',
    ],
    'Gulele': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
    ],
    'Addis Ketema': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
    ],
    'Akaky Kaliti': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
      'Woreda 11', 'Woreda 12',
    ],
    'Lemi Kura': [
      'Woreda 01', 'Woreda 02', 'Woreda 03', 'Woreda 04', 'Woreda 05',
      'Woreda 06', 'Woreda 07', 'Woreda 08', 'Woreda 09', 'Woreda 10',
    ],
  };

  static List<String> get subCities => subCitiesAndWoredas.keys.toList();

  static List<String> getWoredasForSubCity(String subCity) {
    return subCitiesAndWoredas[subCity] ?? ['Woreda 01', 'Woreda 02', 'Woreda 03'];
  }
}
