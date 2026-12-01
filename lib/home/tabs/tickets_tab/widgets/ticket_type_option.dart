import 'package:flutter/material.dart';

/// كارت نوع تذكرة واحد: الأيقونة في النص فوق، وتحتها العنوان والوصف
class TicketTypeOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const TicketTypeOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  static const _gold = Color(0xFFE6B84A);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0x1AE6B84A) : const Color(0xFF171717),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? _gold : const Color(0x33E6B84A),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? _gold : const Color(0xFF262626),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 17,
                color: selected ? Colors.black : _gold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF9A9A9A),
                fontSize: 9,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
