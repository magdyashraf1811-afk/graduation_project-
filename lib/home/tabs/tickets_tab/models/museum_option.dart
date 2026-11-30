class MuseumOption {
  final int id; // الـ museumId اللي بيروح للـ API
  final String name;
  final String imageAsset;
  final String refPrefix; // بادئة كود الحجز المحلي

  const MuseumOption({
    required this.id,
    required this.name,
    required this.imageAsset,
    required this.refPrefix,
  });

  // TODO: راجعي الـ IDs دي مع زميلك (الباك إند)
  // TODO: غيري الصور لما تضيفي صور باقي المتاحف في assets/pubspec
  static const List<MuseumOption> all = [
    MuseumOption(
      id: 1,
      name: 'Grand Egyptian Museum',
      imageAsset: 'assets/images/gem.jpg',
      refPrefix: 'GEM',
    ),
    MuseumOption(
      id: 2,
      name: 'Egyptian Museum in Tahrir',
      imageAsset: 'assets/images/gem.jpg',
      refPrefix: 'EMT',
    ),
    MuseumOption(
      id: 3,
      name: 'National Museum of Egyptian Civilization',
      imageAsset: 'assets/images/gem.jpg',
      refPrefix: 'NMEC',
    ),
    MuseumOption(
      id: 4,
      name: 'Coptic Museum',
      imageAsset: 'assets/images/gem.jpg',
      refPrefix: 'COP',
    ),
  ];
}

/// لغات الجولة
class TourLanguageOption {
  final String label; // اللي بيظهر في الشاشة والتذكرة
  final String apiValue; // اللي بيروح للـ API

  const TourLanguageOption({required this.label, required this.apiValue});

// TODO: اسألي زميلك: القيم المقبولة 'English'/'Arabic' ولا 'en'/'ar'؟
  static const List<TourLanguageOption> all = [
    TourLanguageOption(label: 'English', apiValue: 'English'),
    TourLanguageOption(label: 'Arabic', apiValue: 'Arabic'),
  ];
}