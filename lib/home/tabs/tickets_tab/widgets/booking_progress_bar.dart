import 'package:flutter/material.dart';

/// الشريطين الدهبي اللي فوق (خطوة 1 من 2 / خطوة 2 من 2)
class BookingProgressBar extends StatelessWidget {
  final int step; // 1 أو 2
  final int totalSteps;

  const BookingProgressBar({super.key, required this.step, this.totalSteps = 2});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final active = i < step;
        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsets.only(right: i == totalSteps - 1 ? 0 : 6),
            decoration: BoxDecoration(
              color: active ? const Color(0xFFE6B84A) : const Color(0x40E6B84A),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
