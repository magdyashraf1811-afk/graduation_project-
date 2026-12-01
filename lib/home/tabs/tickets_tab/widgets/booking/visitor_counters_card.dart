import 'package:flutter/material.dart';

import '../../models/ticket_category.dart';

enum VisitorKind { adult, child, student }
class VisitorCountersCard extends StatelessWidget {
  final int adultCount;
  final int childCount;
  final int studentCount;

  final TicketCategory category;

  final void Function(VisitorKind kind, int value) onChanged;

  static const int maxTotal = 10;

  const VisitorCountersCard({
    super.key,
    required this.adultCount,
    required this.childCount,
    required this.studentCount,
    required this.category,
    required this.onChanged,
  });

  int get _total => adultCount + childCount + studentCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row(VisitorKind.adult, 'Adult', 'Ages 12 and over',
            category.adultPrice, adultCount),
        const SizedBox(height: 12),
        _row(VisitorKind.child, 'Child', 'Under 12', category.childPrice,
            childCount),
        const SizedBox(height: 12),
        _row(VisitorKind.student, 'Student', 'With a valid student ID',
            category.studentPrice, studentCount),
      ],
    );
  }

  Widget _row(
      VisitorKind kind,
      String title,
      String info,
      int price,
      int count,
      ) {
    // لازم يفضل زائر واحد على الأقل
    final canMinus = count > 0 && _total > 1;
    final canPlus = _total < maxTotal;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x33E6B84A)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // أيقونة info: بتدوسي عليها يظهر الوصف
                    Tooltip(
                      message: info,
                      triggerMode: TooltipTriggerMode.tap,
                      showDuration: const Duration(seconds: 2),
                      child: const Icon(
                        Icons.info_outline,
                        size: 18,
                        color: Color(0xFFE6B84A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${category.currency} $price',
                  style: const TextStyle(
                    color: Color(0xFFE6B84A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _RoundButton(
            icon: Icons.remove,
            filled: false,
            onTap: canMinus ? () => onChanged(kind, count - 1) : null,
          ),
          Container(
            width: 40,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF262626),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _RoundButton(
            icon: Icons.add,
            filled: true,
            onTap: canPlus ? () => onChanged(kind, count + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final bool filled; // + دهبي ممتلي، - فاضي بإطار
  final VoidCallback? onTap; // null = مقفول

  const _RoundButton({
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.35 : 1,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? const Color(0xFFE6B84A) : Colors.transparent,
            border: filled
                ? null
                : Border.all(color: const Color(0x66FFFFFF), width: 1),
          ),
          child: Icon(
            icon,
            size: 20,
            color: filled ? Colors.black : Colors.white,
          ),
        ),
      ),
    );
  }
}