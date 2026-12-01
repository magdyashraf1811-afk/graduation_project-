enum TicketCategory {
egyptian('Egyptian', 'EGP', 220, 110, 110),
foreigner('Other Nationality', 'USD', 50, 30, 25),
expat('Expatriate', 'EGP', 500, 250, 250);

final String label;
final String currency;
final int adultPrice;
final int childPrice;
final int studentPrice;

const TicketCategory(
this.label,
this.currency,
this.adultPrice,
this.childPrice,
this.studentPrice,
);
}