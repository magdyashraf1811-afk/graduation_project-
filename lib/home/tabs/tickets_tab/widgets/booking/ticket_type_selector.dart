import 'package:flutter/material.dart';

import '../../models/ticket_type.dart';
import 'ticket_type_option.dart';

/// الـ 3 كروت جنب بعض: Regular / With Robot / Self-guided
class TicketTypeSelector extends StatelessWidget {
  final TicketType selected;
  final ValueChanged<TicketType> onChanged;

  const TicketTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const _items = <_Item>[
    _Item(TicketType.regular, Icons.confirmation_number_outlined, 'Regular',
        'Explore at\nyour own pace'),
    _Item(TicketType.robot, Icons.smart_toy_outlined, 'With Robot',
        'A robot guide\njoins you'),
    _Item(TicketType.selfGuided, Icons.qr_code_scanner, 'Self-guided',
        'Scan artifacts\nand learn'),
  ];

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: TicketTypeOption(
                icon: _items[i].icon,
                title: _items[i].title,
                subtitle: _items[i].subtitle,
                selected: selected == _items[i].type,
                onTap: () => onChanged(_items[i].type),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Item {
  final TicketType type;
  final IconData icon;
  final String title;
  final String subtitle;
  const _Item(this.type, this.icon, this.title, this.subtitle);
}