
class MuseumModel {
  final int id;
  final String name;
  final String city;
  final String category;
  final String image;
  final num startingPrice;
  final String currency;

  MuseumModel({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.image,
    required this.startingPrice,
    required this.currency,
  });

  factory MuseumModel.fromJson(Map<String, dynamic> json) {
    return MuseumModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      startingPrice: num.tryParse(
        json['startingPrice'].toString(),
      ) ??
          0,
      currency: json['currency']?.toString() ?? 'EGP',
    );
  }
}
