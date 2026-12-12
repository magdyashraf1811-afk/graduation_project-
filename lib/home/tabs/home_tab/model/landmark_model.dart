class LandmarkModel {
  final int id;
  final String type;
  final String name;
  final String description;
  final String address;
  final String city;
  final String category;
  final num latitude;
  final num longitude;
  final String openingHours;
  final bool isFeatured;
  final num startingPrice;
  final String currency;
  final List<String> images;

  LandmarkModel({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.openingHours,
    required this.isFeatured,
    required this.startingPrice,
    required this.currency,
    required this.images,
  });

  factory LandmarkModel.fromJson(Map<String, dynamic> json) {
    return LandmarkModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      type: json['type']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      latitude: num.tryParse(json['latitude'].toString()) ?? 0,
      longitude: num.tryParse(json['longitude'].toString()) ?? 0,
      openingHours: json['openingHours']?.toString() ?? '',
      isFeatured: json['isFeatured'] == true,
      startingPrice:
      num.tryParse(json['startingPrice'].toString()) ?? 0,
      currency: json['currency']?.toString() ?? 'EGP',
      images: json['images'] is List
          ? List<String>.from(
        (json['images'] as List).map((e) => e.toString()),
      )
          : [],
    );
  }
}
