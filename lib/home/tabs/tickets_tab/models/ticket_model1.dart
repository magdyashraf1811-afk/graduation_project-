import 'ticket_type.dart';

class TicketModel {
  final String museumName;
  final String date;
  final String time;
  final String language;
  final String visitorType;
  final String imageAsset;
  final String bookingRef;
  final TicketType type;

  const TicketModel({
    required this.museumName,
    required this.date,
    required this.time,
    required this.language,
    required this.visitorType,
    required this.imageAsset,
    required this.bookingRef,
    this.type = TicketType.regular,
  });

  /// بتحوّل التذكرة لـ Map عشان تتخزن في الموبايل
  Map<String, dynamic> toJson() => {
    'museumName': museumName,
    'date': date,
    'time': time,
    'language': language,
    'visitorType': visitorType,
    'imageAsset': imageAsset,
    'bookingRef': bookingRef,
    'type': type.name,
  };

  /// بترجّع التذكرة من الـ Map المخزّن
  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      museumName: json['museumName'] as String? ?? '',
      date: json['date'] as String? ?? '',
      time: json['time'] as String? ?? '',
      language: json['language'] as String? ?? '',
      visitorType: json['visitorType'] as String? ?? '',
      imageAsset: json['imageAsset'] as String? ?? '',
      bookingRef: json['bookingRef'] as String? ?? '',
      // لو النوع مش معروف نرجع للعادية بدل ما التطبيق يقع
      type: TicketType.values.firstWhere(
            (t) => t.name == json['type'],
        orElse: () => TicketType.regular,
      ),
    );
  }
}