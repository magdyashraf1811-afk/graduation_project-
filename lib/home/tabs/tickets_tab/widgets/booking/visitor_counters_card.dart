import 'package:flutter/material.dart';

import '../../models/ticket_category.dart';

enum VisitorKind { adult, child, student }

/// 3 كروت للزوار (Adult / Child / Student) بالسعر حسب الفئة المختارة
class VisitorCountersCard extends StatelessWidget {
  final int adultCount;
  final int childCount;
  final int studentCount;

  /// الفئة المختارة (مصري / جنسية تانية / مقيم) عشان الأسعار
  final TicketCategory category;

  /// الأسعار حسب نوع التذكرة + الفئة
  final TicketPrices prices;

  final void Function(VisitorKind kind, int value) onChanged;

  /// أقصى عدد زوار في الحجز الواحد (مجموع بالغ + طفل + طالب)
  final int maxTotal;

  /// بتتنفذ لما اليوزر يدوس + وهو وصل للحد الأقصى (لعرض رسالة).
  /// لو null: زر + بيتقفل لما توصلي للحد.
  final VoidCallback? onMaxReached;

  const VisitorCountersCard({
    super.key,
    required this.adultCount,
    required this.childCount,
    required this.studentCount,
    required this.category,
    required this.prices,
    required this.onChanged,
    this.maxTotal = 30,
    this.onMaxReached,
  });

  int get _total => adultCount + childCount + studentCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row(VisitorKind.adult, 'Adult', 'Ages 12 and over',
            prices.adult, adultCount),
        const SizedBox(height: 12),
        _row(VisitorKind.child, 'Child', 'Under 12', prices.child,
            childCount),
        const SizedBox(height: 12),
        _row(VisitorKind.student, 'Student', 'With a valid student ID',
            prices.student, studentCount),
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
    final atMax = _total >= maxTotal;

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
            onTap: !atMax
                ? () => onChanged(kind, count + 1)
                : onMaxReached,
            dimmed: atMax,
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
  final bool dimmed; // شكله باهت (مقفول بصرياً) حتى لو بيعرض رسالة

  const _RoundButton({
    required this.icon,
    required this.filled,
    required this.onTap,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: (onTap == null || dimmed) ? 0.35 : 1,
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