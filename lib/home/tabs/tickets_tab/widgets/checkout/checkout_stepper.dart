import 'package:flutter/material.dart';

/// شريط الخطوات الأربعة: Date & Tickets / Contact / Payment / Confirm.
/// الخط واحد متصل ورا الدواير (مفيش فواصل)، والجزء الدهبي بيوصل لحد الخطوة الحالية.
class CheckoutStepper extends StatelessWidget {
  final int current; // من 1 لـ 4

  const CheckoutStepper({super.key, required this.current});

  static const _labels = ['Date &\nTickets', 'Contact\nDetails', 'Payment', 'Confirm'];
  static const _gold = Color(0xFFE6B84A);
  static const _off = Color(0x40E6B84A);
  static const _circle = 26.0;
  static const _lineHeight = 2.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final col = constraints.maxWidth / _labels.length; // عرض كل خطوة
        final step = current.clamp(1, _labels.length);

        return Column(
          children: [
            SizedBox(
              height: _circle,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // الخط الخافت: من مركز أول دايرة لمركز آخر دايرة
                  Positioned(
                    left: col / 2,
                    right: col / 2,
                    top: (_circle - _lineHeight) / 2,
                    child: Container(height: _lineHeight, color: _off),
                  ),
                  // الخط الدهبي: لحد مركز الخطوة الحالية
                  Positioned(
                    left: col / 2,
                    top: (_circle - _lineHeight) / 2,
                    child: Container(
                      height: _lineHeight,
                      width: col * (step - 1),
                      color: _gold,
                    ),
                  ),
                  // الدواير فوق الخط
                  Row(
                    children: List.generate(_labels.length, (i) {
                      return Expanded(
                        child: Center(child: _dot(i + 1, step)),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: List.generate(_labels.length, (i) {
                final n = i + 1;
                final active = n == step;
                return Expanded(
                  child: Text(
                    _labels[i],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.2,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: n <= step ? Colors.white : Colors.white38,
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }

  Widget _dot(int n, int step) {
    final done = n < step;
    final active = n == step;
    return Container(
      width: _circle,
      height: _circle,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // خلفية سودا عشان الخط ميبانش من جوه الدايرة
        color: done ? _gold : Colors.black,
        border: Border.all(
          color: (done || active) ? _gold : _off,
          width: 1.5,
        ),
      ),
      child: done
          ? const Icon(Icons.check, size: 15, color: Colors.black)
          : Text(
        '$n',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: active ? _gold : Colors.white38,
        ),
      ),
    );
  }
}
