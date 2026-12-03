import 'package:athaar_app/api/api_exception.dart';
import 'package:flutter/material.dart';

import 'models/booking_draft.dart';
import 'models/payment_method.dart';
import 'models/ticket_model1.dart';
import 'widgets/booking/step_action_button.dart';
import 'widgets/checkout/booking_summary_card.dart';
import 'widgets/checkout/checkout_stepper.dart';

/// الخطوة 3 من الـ checkout: اختيار طريقة الدفع في المتحف + تأكيد الحجز
class PaymentPreferenceScreen extends StatefulWidget {
  final BookingDraft draft;
  final Future<TicketModel> Function(BookingDraft draft) onConfirmBooking;

  const PaymentPreferenceScreen({
    super.key,
    required this.draft,
    required this.onConfirmBooking,
  });

  @override
  State<PaymentPreferenceScreen> createState() =>
      _PaymentPreferenceScreenState();
}

class _PaymentPreferenceScreenState extends State<PaymentPreferenceScreen> {
  static const _gold = Color(0xFFE6B84A);

  bool _agreed = false;
  bool _submitting = false;

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _confirm() async {
    if (_submitting) return;
    if (!_agreed) {
      _message('Please confirm that the visitor details are correct');
      return;
    }
    setState(() => _submitting = true);
    try {
      final ticket = await widget.onConfirmBooking(widget.draft);
      if (!mounted) return;
      Navigator.pop(context, ticket); // الحجز تم
    } on SlotFullException catch (e) {
      _message('${e.message} — please go back and choose another time.');
      if (mounted) setState(() => _submitting = false);
    } on ApiException catch (e) {
      _message(e.message);
      if (mounted) setState(() => _submitting = false);
    } catch (e) {
      debugPrint('BOOKING ERROR: $e');
      _message('Could not reach the server');
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            children: [
              const CheckoutStepper(current: 3),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                          children: [
                            TextSpan(text: 'Review & '),
                            TextSpan(
                              text: 'payment',
                              style: TextStyle(color: _gold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _contactCard(d),
                      const SizedBox(height: 22),
                      const Text(
                        'How would you like to pay at the museum?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Choose your preferred payment method for when you '
                            'arrive at the museum ticket counter.',
                        style: TextStyle(
                          color: Color(0xFFB0B0B0),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _paymentGrid(d),
                      const SizedBox(height: 14),
                      _noticeBox(),
                      const SizedBox(height: 14),
                      _agreeRow(),
                      const SizedBox(height: 18),
                      BookingSummaryCard(draft: d),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed:
                    _submitting ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0x66E6B84A)),
                      minimumSize: const Size(0, 54),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StepActionButton(
                      label: 'Confirm Booking',
                      onPressed: _confirm,
                      loading: _submitting,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- كارت بيانات التواصل ----
  Widget _contactCard(BookingDraft d) {
    Widget item(String k, String v) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              k,
              style: const TextStyle(
                color: Color(0xFFB0B0B0),
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x33E6B84A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Visitor Contact Details',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: _submitting ? null : () => Navigator.pop(context),
                child: const Text(
                  'Edit Details',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                    decorationColor: _gold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          item('Full Name', d.fullName),
          item('Email', d.email),
          item('Mobile', d.phone),
          item('Nationality', d.nationalityName),
        ],
      ),
    );
  }

  // ---- اختيارات الدفع (2 × 2) ----
  Widget _paymentGrid(BookingDraft d) {
    const methods = PaymentMethod.values;
    Widget option(PaymentMethod m) {
      final selected = d.payment == m;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => d.payment = m),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? const Color(0x26E6B84A) : const Color(0xFF171717),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? _gold : const Color(0x33E6B84A),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? _gold : Colors.white38,
                          width: 1.5,
                        ),
                      ),
                      child: selected
                          ? Center(
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: _gold,
                          ),
                        ),
                      )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        m.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(m.icon, size: 18, color: _gold),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  m.description,
                  style: const TextStyle(
                    color: Color(0xFFB0B0B0),
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              option(methods[0]),
              const SizedBox(width: 10),
              option(methods[1]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              option(methods[2]),
              const SizedBox(width: 10),
              option(methods[3]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _noticeBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x1AE6B84A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x33E6B84A)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, size: 16, color: _gold),
          SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  color: Color(0xFFD0D0D0),
                  fontSize: 12,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: 'No online payment or card details are collected '
                        'in this app. ',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: 'You will pay in person at the museum upon arrival.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _agreeRow() {
    return GestureDetector(
      onTap: () => setState(() => _agreed = !_agreed),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: _agreed ? _gold : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: _agreed ? _gold : Colors.white38),
            ),
            child: _agreed
                ? const Icon(Icons.check, size: 15, color: Colors.black)
                : null,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'I confirm that all visitor details match their official IDs '
                  'and accept the museum visit & booking guidelines.',
              style: TextStyle(
                color: Color(0xFFD0D0D0),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}