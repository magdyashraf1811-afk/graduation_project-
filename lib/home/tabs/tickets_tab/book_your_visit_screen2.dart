import 'package:flutter/material.dart';
import 'package:athaar_app/providers/tickets_provider.dart';
import 'models/ticket_model1.dart';
import 'models/ticket_type.dart';
import 'scan_artifact_screen.dart';
import 'widgets/ticket/booking_tabs.dart';
import 'widgets/ticket/continue_payment_button.dart';
import 'widgets/ticket/ticket_card.dart';
import 'widgets/ticket/visit_header.dart';

/// شاشة "My Ticket": بتعرض كل التذاكر اللي اتحجزت تحت بعض (الأحدث فوق)
class BookYourVisitScreen2 extends StatelessWidget {
  /// آخر تذكرة اتحجزت (بنستعملها لو القايمة فاضية لأي سبب)
  final TicketModel ticket;

  const BookYourVisitScreen2({super.key, required this.ticket});

  void _startSelfGuidedTour(BuildContext context) {
    // rootNavigator: عشان الشاشة تفتح كاملة فوق الـ bottom bar
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => const ScanArtifactScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VisitHeader(),
                const SizedBox(height: 20),
                BookingTabs(
                  isMyBookingSelected: true,
                  // رجوع لشاشة الحجز (بتبدأ من الخطوة 1)
                  onBookNewTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: 20),
                ListenableBuilder(
                  listenable: TicketsProvider.instance,
                  builder: (context, _) {
                    final saved = TicketsProvider.instance.tickets;
                    // الأحدث فوق
                    final all =
                    saved.isEmpty ? [ticket] : saved.reversed.toList();
                    return Column(
                      children: [
                        for (final t in all) ...[
                          TicketCard(ticket: t),
                          if (t.type == TicketType.selfGuided) ...[
                            const SizedBox(height: 12),
                            ContinuePaymentButton(
                              label: 'Start Self-Guided Tour',
                              onPressed: () => _startSelfGuidedTour(context),
                            ),
                          ],
                          const SizedBox(height: 20),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}