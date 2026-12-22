class SeaweedInfo {
  final String id;
  final String scientificName;
  final String englishName;
  final String filipinoName;
  final String bisayaName;

  final String englishDescription;
  final String filipinoDescription;
  final String bisayaDescription;

  final String englishIdentification;
  final String filipinoIdentification;
  final String bisayaIdentification;

  final String englishHabitat;
  final String filipinoHabitat;
  final String bisayaHabitat;

  final String englishUses;
  final String filipinoUses;
  final String bisayaUses;

  final String imagePath;

  const SeaweedInfo({
    required this.id,
    required this.scientificName,
    required this.englishName,
    required this.filipinoName,
    required this.bisayaName,
    required this.englishDescription,
    required this.filipinoDescription,
    required this.bisayaDescription,
    required this.englishIdentification,
    required this.filipinoIdentification,
    required this.bisayaIdentification,
    required this.englishHabitat,
    required this.filipinoHabitat,
    required this.bisayaHabitat,
    required this.englishUses,
    required this.filipinoUses,
    required this.bisayaUses,
    required this.imagePath,
  });

  String getName(String language) {
    switch (language) {
      case 'Filipino':
        return filipinoName;

      case 'Bisaya':
        return bisayaName;

      case 'English':
      default:
        return englishName;
    }
  }

  String getDescription(String language) {
    switch (language) {
      case 'Filipino':
        return filipinoDescription;

      case 'Bisaya':
        return bisayaDescription;

      case 'English':
      default:
        return englishDescription;
    }
  }

  String getIdentification(String language) => switch (language) {
    'Filipino' => filipinoIdentification,
    'Bisaya' => bisayaIdentification,
    _ => englishIdentification,
  };

  String getHabitat(String language) => switch (language) {
    'Filipino' => filipinoHabitat,
    'Bisaya' => bisayaHabitat,
    _ => englishHabitat,
  };

  String getUses(String language) => switch (language) {
    'Filipino' => filipinoUses,
    'Bisaya' => bisayaUses,
    _ => englishUses,
  };

  bool matchesSearch(String query, String language) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return true;
    }

    return scientificName.toLowerCase().contains(normalizedQuery) ||
        getName(language).toLowerCase().contains(normalizedQuery);
  }
}
