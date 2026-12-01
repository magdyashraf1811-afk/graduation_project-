import 'package:flutter/material.dart';

import '../../models/ticket_category.dart';

class TicketCategoryTabs extends StatelessWidget {
  final TicketCategory selected;
  final ValueChanged<TicketCategory> onChanged;

  const TicketCategoryTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const _gold = Color(0xFFE6B84A);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final category in TicketCategory.values) ...[
            _pill(category),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }

  Widget _pill(TicketCategory category) {
    final isSelected = category == selected;
    return GestureDetector(
      onTap: () => onChanged(category),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? _gold : const Color(0xFF171717),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? _gold : const Color(0x33E6B84A),
          ),
        ),
        child: Text(
          category.label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}