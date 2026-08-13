/// Static reference data for Malawi's administrative regions and districts.
/// Used to drive the Region / District dropdowns on the patient form so
/// values are consistent and validated, instead of free-text entry.
class MalawiLocations {
  static const List<String> regions = [
    'Northern',
    'Central',
    'Southern',
  ];

  static const Map<String, List<String>> districtsByRegion = {
    'Northern': [
      'Chitipa',
      'Karonga',
      'Likoma',
      'Mzimba',
      'Nkhata Bay',
      'Rumphi',
      'Mzuzu City',
    ],
    'Central': [
      'Dedza',
      'Dowa',
      'Kasungu',
      'Lilongwe',
      'Mchinji',
      'Nkhotakota',
      'Ntcheu',
      'Ntchisi',
      'Salima',
      'Lilongwe City',
    ],
    'Southern': [
      'Balaka',
      'Blantyre',
      'Chikwawa',
      'Chiradzulu',
      'Machinga',
      'Mangochi',
      'Mulanje',
      'Mwanza',
      'Neno',
      'Nsanje',
      'Phalombe',
      'Thyolo',
      'Zomba',
      'Blantyre City',
      'Zomba City',
    ],
  };

  /// Flat list of every district, used when a region hasn't been chosen yet.
  static List<String> get allDistricts =>
      districtsByRegion.values.expand((d) => d).toList()..sort();

  static List<String> districtsFor(String? region) {
    if (region == null || !districtsByRegion.containsKey(region)) {
      return allDistricts;
    }
    return districtsByRegion[region]!;
  }
}
