/// فئة التذكرة حسب الجنسية: مصري / جنسية تانية / مقيم في مصر.
/// الأسعار مبقتش هنا، بتيجي من السيرفر (priceTable) في availability_info.dart.
enum TicketCategory {
  egyptian('Egyptian', 'egyptian'),
  foreigner('Other Nationality', 'foreigner'),
  expat('Expatriate', 'expatriate');

  final String label;

  /// الكود اللي السيرفر بيستخدمه (nationality)
  final String apiCode;

  const TicketCategory(this.label, this.apiCode);
}