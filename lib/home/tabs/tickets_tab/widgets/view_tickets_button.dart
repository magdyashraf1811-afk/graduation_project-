import 'package:flutter/material.dart';

/// زرار رفيع بعرض الشاشة كلها: View My Tickets
class ViewTicketsButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ViewTicketsButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 42, // رفيع
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(
          Icons.confirmation_number_outlined,
          size: 18,
          color: Color(0xFFE6B84A),
        ),
        label: const Text(
          'View My Tickets',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFF171717),
          side: const BorderSide(color: Color(0x80E6B84A)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}