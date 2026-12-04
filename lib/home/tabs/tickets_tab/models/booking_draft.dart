import 'payment_method.dart';
import 'ticket_category.dart';

/// كل بيانات الحجز اللي بتتجمع قبل التأكيد (التذاكر + التواصل + الدفع)
class BookingDraft {
  // ---- من شاشتين الحجز ----
  final String ticketTypeLabel; // Museum Ticket / Self-Guided Tour / Robot Tour
  final String museumName;
  final String dateLabel;
  final String timeLabel;
  final String? languageLabel; // null للتذكرة العادية
  final int adults;
  final int children;
  final int students;
  final TicketCategory category;
  final TicketPrices prices; // الأسعار حسب نوع التذكرة

  /// الجنسية المختارة في الحجز (ممكن تتغير في شاشة التواصل)
  final String? nationality;

  // ---- من شاشة التواصل ----
  String fullName = '';
  String email = '';
  String phone = ''; // كامل بكود الدولة
  String nationalityName = '';

  // ---- من شاشة الدفع ----
  PaymentMethod payment = PaymentMethod.card;

  BookingDraft({
    required this.ticketTypeLabel,
    required this.museumName,
    required this.dateLabel,
    required this.timeLabel,
    required this.adults,
    required this.children,
    required this.students,
    required this.category,
    required this.prices,
    this.languageLabel,
    this.nationality,
  });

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
  String get totalLabel => '${category.currency} ${total.toStringAsFixed(2)}';
}