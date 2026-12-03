/// دولة: بتستخدم في الجنسية وفي كود الموبايل
class Country {
  final String name;
  final String iso; // كود الدولة (EG, BR...) عشان العلم
  final String dial; // كود الاتصال

  const Country(this.name, this.iso, this.dial);

  /// العلم (إيموجي) من الـ iso
  String get flag => String.fromCharCodes(
    iso.toUpperCase().codeUnits.map((c) => c + 127397),
  );

  /// لإضافة دولة: ضيفي سطر جديد هنا.
  static const List<Country> all = [
    Country('Egypt (مصر)', 'EG', '+20'),
    Country('Brazil', 'BR', '+55'),
    Country('Canada', 'CA', '+1'),
    Country('China', 'CN', '+86'),
    Country('Japan', 'JP', '+81'),
    Country('Russia', 'RU', '+7'),
    Country('Syria', 'SY', '+963'),
    Country('Iraq', 'IQ', '+964'),
    Country('Sudan', 'SD', '+249'),
    Country('Morocco', 'MA', '+212'),
    Country('Algeria', 'DZ', '+213'),
    Country('Tunisia', 'TN', '+216'),
    Country('Libya', 'LY', '+218'),
    Country('Spain', 'ES', '+34'),
  ];

  /// بتلاقي الدولة بالاسم (بتتجاهل الجزء العربي بين الأقواس)
  static Country? byName(String? name) {
    if (name == null) return null;
    for (final c in all) {
      if (c.name == name || c.name.startsWith('$name ')) return c;
    }
    return null;
  }
}