import 'package:flutter/material.dart';

/// شريط الخطوات الأربعة: Date & Tickets / Contact / Payment / Confirmation
class CheckoutStepper extends StatelessWidget {
  final int current; // من 1 لـ 4

  const CheckoutStepper({super.key, required this.current});

  static const _labels = ['Date &\nTickets', 'Contact\nDetails', 'Payment', 'Confirm'];
  static const _gold = Color(0xFFE6B84A);
  static const _off = Color(0x40E6B84A);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(4, (i) {
        final n = i + 1;
        final done = n < current;
        final active = n == current;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 2,
                      color: i == 0
                          ? Colors.transparent
                          : (n <= current ? _gold : _off),
                    ),
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? _gold : Colors.transparent,
                      border: Border.all(color: (done || active) ? _gold : _off),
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
                  ),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: i == 3
                          ? Colors.transparent
                          : (n < current ? _gold : _off),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _labels[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.2,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: (done || active) ? Colors.white : Colors.white38,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

