import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// شكل الصندوق المشترك (نفس ستايل باقي الحقول)
BoxDecoration checkoutBoxDecoration({bool error = false}) => BoxDecoration(
  color: const Color(0xFF171717),
  borderRadius: BorderRadius.circular(16),
  border: Border.all(
    color: error ? const Color(0xFFE5484D) : const Color(0x33E6B84A),
  ),
);

/// عنوان الحقل (أبيض بولد)
class CheckoutLabel extends StatelessWidget {
  final String text;
  const CheckoutLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
  );
}

/// رسالة الخطأ الحمرا تحت الحقل
class CheckoutError extends StatelessWidget {
  final String? text;
  const CheckoutError(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        text!,
        style: const TextStyle(color: Color(0xFFE5484D), fontSize: 12),
      ),
    );
  }
}

/// حقل نص بأيقونة وعنوان
class CheckoutField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onChanged;

  const CheckoutField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.errorText,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
    this.inputFormatters,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckoutLabel(label),
        Container(
          decoration: checkoutBoxDecoration(error: errorText != null),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFFE6B84A)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  textCapitalization: capitalization,
                  inputFormatters: inputFormatters,
                  onChanged: (_) => onChanged?.call(),
                  cursorColor: const Color(0xFFE6B84A),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    hintText: hint,
                    hintStyle: const TextStyle(
                      color: Color(0xFF6E6E6E),
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        CheckoutError(errorText),
      ],
    );
  }
}