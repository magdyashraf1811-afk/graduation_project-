import 'package:flutter/material.dart';

import '../../models/booking_draft.dart';

/// كارت "Booking Summary" (المتحف، التاريخ، الوقت، الزوار، السعر)
class BookingSummaryCard extends StatelessWidget {
  final BookingDraft draft;
  const BookingSummaryCard({super.key, required this.draft});

  static const _gold = Color(0xFFE6B84A);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x33E6B84A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Booking Summary',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          _row(Icons.account_balance, 'Museum', draft.museumName),
          _row(Icons.calendar_today_outlined, 'Date', draft.dateLabel),
          _row(Icons.access_time, 'Time', draft.timeLabel),
          _row(Icons.confirmation_number_outlined, 'Ticket Type',
              draft.ticketTypeLabel),
          if (draft.languageLabel != null)
            _row(Icons.translate, 'Language', draft.languageLabel!),
          _row(Icons.people_outline, 'Visitors', draft.visitorsLabel),
          _row(null, 'Ticket Price', draft.totalLabel),
          _row(null, 'Payment Location', 'At Museum', valueColor: _gold),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0x26E6B84A),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Due at Museum',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  draft.totalLabel,
                  style: const TextStyle(
                    color: _gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData? icon, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: icon == null ? null : Icon(icon, size: 16, color: _gold),
          ),
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 13),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}