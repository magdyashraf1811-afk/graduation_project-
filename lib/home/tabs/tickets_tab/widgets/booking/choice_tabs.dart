import 'package:flutter/material.dart';
import 'package:athaar_app/utils/app_colors.dart';

class ChoiceTabs extends StatelessWidget {
  final List<String> options;
  final int selectedIndex; // -1 يعني مفيش اختيار
  final ValueChanged<int> onChanged;
  final bool enabled;

  const ChoiceTabs({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: IgnorePointer(
        ignoring: !enabled, // لو مقفولة، الضغط مش بيعمل حاجة
        child: Row(
          children: [
            for (var i = 0; i < options.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i < options.length - 1 ? 10 : 0,
                  ),
                  child: _Choice(
                    label: options[i],
                    selected: i == selectedIndex,
                    onTap: () => onChanged(i),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected ? null : AppColors.goldGlowColor,
          gradient: selected
              ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.gold, AppColors.goldColor],
          )
              : null,
          border: Border.all(
            color: selected ? AppColors.goldColor : AppColors.goldBorderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : AppColors.goldColor,
            fontSize: 14,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}