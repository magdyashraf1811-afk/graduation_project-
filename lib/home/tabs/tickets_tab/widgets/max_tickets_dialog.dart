import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// رسالة "الحد الأقصى للتذاكر" (حجز الروبوت)
class MaxTicketsDialog extends StatelessWidget {
  final int max;

  const MaxTicketsDialog({super.key, required this.max});

  static Future<void> show(BuildContext context, {required int max}) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black38,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: MaxTicketsDialog(max: max),
      ),
    );
  }

  static const _gold = Color(0xFFE6B84A);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0D0D0D),
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0x80E6B84A)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Maximum Tickets Limit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x26E6B84A),
                    ),
                    child: const Icon(Icons.close, size: 16, color: _gold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0x26E6B84A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x33E6B84A)),
              ),
              child: Text(
                'This booking is for individuals and families only, '
                    'with a maximum of $max tickets per booking.',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}