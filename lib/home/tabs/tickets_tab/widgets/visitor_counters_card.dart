import 'package:flutter/material.dart';

enum VisitorKind { adult, child, student }

/// كارت عدّادات الزوار: Adult / Child / Student
class VisitorCountersCard extends StatelessWidget {
  final int adultCount;
  final int childCount;
  final int studentCount;

  /// الطالب متاح للمصريين بس
  final bool studentsEnabled;

  final void Function(VisitorKind kind, int value) onChanged;

  static const int maxTotal = 10;

  const VisitorCountersCard({
    super.key,
    required this.adultCount,
    required this.childCount,
    required this.studentCount,
    required this.studentsEnabled,
    required this.onChanged,
  });

  int get _total => adultCount + childCount + studentCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x33E6B84A)),
      ),
      child: Column(
        children: [
          _row(VisitorKind.adult, 'Adult', 'Ages 12 and over', adultCount, true),
          _divider(),
          _row(VisitorKind.child, 'Child', 'Under 12', childCount, true),
          _divider(),
          _row(VisitorKind.student, 'Student', 'With a valid student ID',
              studentCount, studentsEnabled),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(horizontal: 16),
    color: const Color(0x1AFFFFFF),
  );

  Widget _row(
      VisitorKind kind,
      String title,
      String subtitle,
      int count,
      bool enabled,
      ) {
    // لازم يفضل زائر واحد على الأقل
    final canMinus = enabled && count > 0 && _total > 1;
    final canPlus = enabled && _total < maxTotal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF9A9A9A),
                      fontSize: 12,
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
            SizedBox(
              width: 38,
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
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