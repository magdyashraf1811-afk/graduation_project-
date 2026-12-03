
class MuseumDetailsModel {
  final int id;
  final String name;
  final String description;
  final String category;
  final List<String> images;

  MuseumDetailsModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.images,
  });

  factory MuseumDetailsModel.fromJson(Map<String, dynamic> json) {
    return MuseumDetailsModel(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      images: List<String>.from(json['images'] ?? []),
    );
  }
}
