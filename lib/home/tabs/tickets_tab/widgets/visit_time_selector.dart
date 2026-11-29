import 'package:flutter/material.dart';
import 'package:athaar_app/utils/app_colors.dart';

class VisitTimeSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final Set<String> unavailable; // الأوقات اللي اتملت

  const VisitTimeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.unavailable = const {},
  });

  /// الأوقات الممكنة للزيارة
  static const times = [
    '09:00 AM',
    '11:00 AM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.4,
      children: [
        for (final time in times)
          _TimeChip(
            label: time,
            selected: time == selected,
            enabled: !unavailable.contains(time),
            onTap: () => onChanged(time),
          ),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _TimeChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // الوقت المقفول: باهت، من غير اختيار، ومش بيتضغط
    final isSelected = selected && enabled;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.35,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: isSelected ? null : AppColors.goldGlowColor,
            gradient: isSelected
                ? const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.gold, AppColors.goldColor],
            )
                : null,
            border: Border.all(
              color: isSelected ? AppColors.goldColor : AppColors.goldBorderColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : AppColors.goldColor,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              decoration: enabled ? null : TextDecoration.lineThrough,
            ),
          ),
        ),
      ),
    );
  }
}