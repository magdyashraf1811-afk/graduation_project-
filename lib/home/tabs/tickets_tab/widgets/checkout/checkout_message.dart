import 'dart:async';

import 'package:flutter/widgets.dart';

/// رسالة قصيرة فوق الشاشة (بديل الـ SnackBar).
/// مبتحتاجش ScaffoldMessenger، وبتظهر فوق شريط التنقل اللي تحت.
class CheckoutMessage {
  CheckoutMessage._();

  static OverlayEntry? _current;

  static void show(BuildContext context, String text) {
    _current?.remove();
    _current = null;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final top = MediaQuery.of(context).padding.top + 12;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: 16,
        right: 16,
        top: top,
        child: IgnorePointer(child: _Toast(text)),
      ),
    );

    _current = entry;
    overlay.insert(entry);

    Timer(const Duration(seconds: 4), () {
      if (_current == entry) {
        entry.remove();
        _current = null;
      }
    });
  }
}

class _Toast extends StatelessWidget {
  final String text;
  const _Toast(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2420),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8B56B), width: 1),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 13,
          height: 1.35,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.none,
        ),
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}