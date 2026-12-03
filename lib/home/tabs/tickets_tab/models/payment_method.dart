import 'package:flutter/material.dart';

/// طرق الدفع اللي اليوزر بيختار منها (الدفع بيتم في المتحف)
enum PaymentMethod {
  card(
    'Visa / Card',
    'Pay via POS terminal at the museum (Visa, Mastercard, Meeza).',
    Icons.credit_card,
  ),
  cash(
    'Cash',
    'Pay in cash directly at the museum entrance desk.',
    Icons.payments_outlined,
  ),
  applePay(
    'Apple Pay',
    'Tap to pay with Apple Pay at the museum POS counter.',
    Icons.phone_iphone,
  ),
  wallet(
    'Mobile Wallet',
    'Pay using your e-wallet on arrival at the museum.',
    Icons.account_balance_wallet_outlined,
  );

  final String label;
  final String description;
  final IconData icon;

  const PaymentMethod(this.label, this.description, this.icon);
}