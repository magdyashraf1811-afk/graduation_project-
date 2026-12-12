import 'availability_info.dart';
import 'ticket_category.dart';

/// كل بيانات الحجز اللي بتتجمع قبل التأكيد (التذاكر + التواصل + الدفع)
class BookingDraft {
  /// رد الـ availability (فيه الدول وطرق الدفع واللغات)
  final AvailabilityInfo info;

  // ---- اللي هيتبعت للسيرفر ----
  final int museumId;
  final String visitDate; // 2026-12-15
  final String timeCode; // 09:00
  final String tourType; // regular / robot / self_guided
  final String? languageCode; // en, ar... (null للتذكرة العادية)

  // ---- للعرض ----
  final String ticketTypeLabel; // Museum Ticket / Self-Guided Tour / Robot Tour
  final String museumName;
  final String dateLabel;
  final String timeLabel;
  final String? languageLabel;

  final int adults;
  final int children;
  final int students;
  final TicketCategory category;
  final TicketPrices prices;

  /// كود الدولة المختارة في الحجز (EG أو غيرها) عشان نجهّز بيها شاشة التواصل
  final String? nationalityCode;

  // ---- من شاشة التواصل ----
  String fullName = '';
  String email = '';
  String phone = ''; // كامل بكود الدولة: +201001234567
  String nationalityLabel = ''; // Egypt (مصر)

  // ---- من شاشة الدفع ----
  late String paymentCode;

  BookingDraft({
    required this.info,
    required this.museumId,
    required this.visitDate,
    required this.timeCode,
    required this.tourType,
    required this.ticketTypeLabel,
    required this.museumName,
    required this.dateLabel,
    required this.timeLabel,
    required this.adults,
    required this.children,
    required this.students,
    required this.category,
    required this.prices,
    this.languageCode,
    this.languageLabel,
    this.nationalityCode,
  }) {
    final methods = info.paymentMethods;
    paymentCode = methods.any((m) => m.code == 'card')
        ? 'card'
        : (methods.isNotEmpty ? methods.first.code : 'cash');
  }

  int get totalVisitors => adults + children + students;

  /// "2 Adults, 1 Child, 1 Student"
  String get visitorsLabel {
    final parts = <String>[];
    if (adults > 0) parts.add('$adults ${adults == 1 ? 'Adult' : 'Adults'}');
    if (children > 0) {
      parts.add('$children ${children == 1 ? 'Child' : 'Children'}');
    }
    if (students > 0) {
      parts.add('$students ${students == 1 ? 'Student' : 'Students'}');
    }
    return parts.join(', ');
  }

  int get total =>
      adults * prices.adult +
          children * prices.child +
          students * prices.student;

  /// "EGP 550.00"
  String get totalLabel => '${prices.currency} ${total.toStringAsFixed(2)}';
}