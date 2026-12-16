import 'package:flutter/material.dart';

import '../../models/availability_info.dart';

/// اختيار الموعد من المواعيد اللي جاية من الـ API (المقفول بيبقى باهت)
class TimeSlotSelector extends StatelessWidget {
  final List<TimeSlot> slots;
  final String? selected; // time زي "09:00"
  final ValueChanged<TimeSlot> onChanged;

  const TimeSlotSelector({
    super.key,
    required this.slots,
    required this.selected,
    required this.onChanged,
  });

  static const _gold = Color(0xFFE6B84A);

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return const Text(
        'No times available for this date',
        style: TextStyle(color: Color(0xFFB0B0B0), fontSize: 13),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final width = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final s in slots)
              SizedBox(
                width: width,
                child: _chip(s, s.time == selected),
              ),
          ],
        );
      },
    );
  }

  Widget _chip(TimeSlot s, bool isSelected) {
    final enabled = s.available;
    return GestureDetector(
      onTap: enabled ? () => onChanged(s) : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? _gold : const Color(0xFF171717),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? _gold : const Color(0x33E6B84A),
            ),
          ),
          child: Column(
            children: [
              Text(
                s.rangeLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!enabled) ...[
                const SizedBox(height: 2),
                const Text(
                  'Fully booked',
                  style: TextStyle(color: Color(0xFFE5484D), fontSize: 10),
                ),
              ] else if (s.remaining != null && s.remaining! <= 5) ...[
                const SizedBox(height: 2),
                Text(
                  '${s.remaining} left',
                  style: TextStyle(
                    color: isSelected ? Colors.black87 : _gold,
                    fontSize: 10,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}