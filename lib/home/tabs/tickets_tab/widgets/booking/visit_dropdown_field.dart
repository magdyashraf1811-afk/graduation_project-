import 'package:material_ui/material_ui.dart';
import 'package:athaar_app/utils/app_colors.dart';

class VisitDropdownField<T> extends StatelessWidget {
  final String label;
  final String placeholder;
  final IconData icon;
  final List<T> options;
  final T? value;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  const VisitDropdownField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.icon,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.value,
  });

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.6,
          ),
          decoration: BoxDecoration(
            color: AppColors.fieldBgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.goldColor.withOpacity(0.4)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (_, i) {
                      final option = options[i];
                      final selected = option == value;
                      return ListTile(
                        title: Text(
                          labelOf(option),
                          style: TextStyle(
                            color: selected ? AppColors.goldColor : Colors.white,
                            fontSize: 14,
                            fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(Icons.check, color: AppColors.goldColor)
                            : null,
                        onTap: () => Navigator.pop(sheetContext, option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.fieldBgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.goldColor.withOpacity(0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.goldColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hasValue ? labelOf(value as T) : placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: hasValue ? Colors.white : Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.goldColor,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}