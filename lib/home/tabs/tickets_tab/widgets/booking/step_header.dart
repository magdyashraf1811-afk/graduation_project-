import 'package:flutter/material.dart';

/// "STEP 1 OF 2" + العنوان (جزء منه دهبي) + الوصف، وزرار رجوع اختياري
class StepHeader extends StatelessWidget {
  final int step;
  final int totalSteps;
  final String title; // الجزء الأبيض
  final String highlight; // الجزء الدهبي
  final String subtitle;
  final VoidCallback? onBack; // لو null الزرار مش بيظهر

  const StepHeader({
    super.key,
    required this.step,
    required this.title,
    required this.highlight,
    required this.subtitle,
    this.totalSteps = 2,
    this.onBack,
  });

  static const _gold = Color(0xFFE6B84A);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (onBack != null) ...[
              GestureDetector(
                onTap: onBack,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF171717),
                    border: Border.all(color: const Color(0x33E6B84A)),
                  ),
                  child: const Icon(
                    Icons.chevron_left,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Text(
              'STEP $step OF $totalSteps',
              style: const TextStyle(
                color: _gold,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        RichText(
          text: TextSpan(
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
            children: [
              TextSpan(text: '$title '),
              TextSpan(text: highlight, style: const TextStyle(color: _gold)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 13),
        ),
      ],
    );
  }
}