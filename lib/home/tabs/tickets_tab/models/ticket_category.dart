import 'ticket_type.dart';

/// أسعار فئة واحدة (بالغ / طفل / طالب)
class TicketPrices {
  final int adult;
  final int child;
  final int student;

  const TicketPrices(this.adult, this.child, this.student);
}

/// فئة التذكرة: مصري / جنسية تانية / مقيم في مصر.
/// الأسعار بتختلف حسب نوع التذكرة (عادية / روبوت / Self-guided).
enum TicketCategory {
  egyptian('Egyptian', 'EGP'),
  foreigner('Other Nationality', 'USD'),
  expat('Expatriate', 'EGP');

  final String label;
  final String currency;

  const TicketCategory(this.label, this.currency);

  /// الأسعار حسب نوع التذكرة
  TicketPrices pricesFor(TicketType type) {
    switch (type) {
      case TicketType.regular:
        return switch (this) {
          TicketCategory.egyptian => const TicketPrices(220, 110, 110),
          TicketCategory.foreigner => const TicketPrices(34, 18, 18),
          TicketCategory.expat => const TicketPrices(1000, 500, 500),
        };
      case TicketType.robot:
        return switch (this) {
          TicketCategory.egyptian => const TicketPrices(400, 200, 200),
          TicketCategory.foreigner => const TicketPrices(50, 25, 25),
          TicketCategory.expat => const TicketPrices(1350, 700, 700),
        };
      default: // Self-guided
        return switch (this) {
          TicketCategory.egyptian => const TicketPrices(350, 175, 175),
          TicketCategory.foreigner => const TicketPrices(40, 20, 20),
          TicketCategory.expat => const TicketPrices(1200, 600, 600),
        };
    }
  }
}