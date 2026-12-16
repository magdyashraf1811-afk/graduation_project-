import 'package:athaar_app/api/api_exception.dart';
import 'package:athaar_app/api/otp_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/booking_draft.dart';
import 'models/availability_info.dart';
import 'models/ticket_model1.dart';
import 'payment_preference_screen.dart';
import 'widgets/booking/visit_dropdown_field.dart';
import 'widgets/checkout/checkout_field.dart';
import 'widgets/checkout/checkout_stepper.dart';
import 'widgets/checkout/verification_dialog.dart';
import 'widgets/booking/step_action_button.dart';

/// الخطوة 2 من الـ checkout: بيانات التواصل + التحقق من الإيميل
class ContactDetailsScreen extends StatefulWidget {
  final BookingDraft draft;

  /// بتنفّذ الحجز فعلياً (بتيجي من شاشة الحجز)
  final Future<TicketModel> Function(BookingDraft draft) onConfirmBooking;

  const ContactDetailsScreen({
    super.key,
    required this.draft,
    required this.onConfirmBooking,
  });

  @override
  State<ContactDetailsScreen> createState() => _ContactDetailsScreenState();
}

class _ContactDetailsScreenState extends State<ContactDetailsScreen> {
  static const _gold = Color(0xFFE6B84A);

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  late ApiCountry _dial; // كود دولة الموبايل
  ApiCountry? _nationality;

  List<ApiCountry> get _countries => widget.draft.info.countries;

  /// الدول اللي ليها كود اتصال (من غير "Other")
  List<ApiCountry> get _dialCountries =>
      _countries.where((c) => c.dialCode != null).toList();

  ApiCountry? _byCode(String? code) {
    for (final c in _countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  String? _nameErr, _emailErr, _phoneErr, _natErr;
  bool _sending = false;
  String? _verifiedEmail; // لو الإيميل اتأكد قبل كده منطلبش الكود تاني

  @override
  void initState() {
    super.initState();
    _nationality = _byCode(widget.draft.nationalityCode);
    _dial = (_nationality?.dialCode != null ? _nationality : null) ??
        _byCode('EG') ??
        _dialCountries.first;
    _name.text = widget.draft.fullName;
    _email.text = widget.draft.email;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _showError(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  bool _validate() {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');

    setState(() {
      _nameErr = name.length < 3 ? 'Please enter your full name' : null;
      _emailErr = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email)
          ? null
          : 'Please enter a valid email address';
      _phoneErr = (digits.length < 7 || digits.length > 12)
          ? 'Please enter a valid mobile number'
          : null;
      _natErr = _nationality == null ? 'Please select your nationality' : null;
    });
    return _nameErr == null &&
        _emailErr == null &&
        _phoneErr == null &&
        _natErr == null;
  }

  Future<void> _verifyAndContinue() async {
    if (_sending || !_validate()) return;

    final email = _email.text.trim();
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '').replaceFirst(
      RegExp(r'^0+'),
      '',
    );

    widget.draft
      ..fullName = _name.text.trim()
      ..email = email
      ..phone = '${_dial.dialCode}$digits'
      ..nationalityLabel = _nationality!.label;

    // لو الإيميل اتأكد قبل كده (رجعت من شاشة الدفع) نكمل على طول
    var verified = _verifiedEmail == email;

    if (!verified) {
      setState(() => _sending = true);
      try {
        await OtpService.instance.sendCode(email);
      } on ApiException catch (e) {
        _showError(e.message);
        return;
      } catch (_) {
        _showError('Could not reach the server');
        return;
      } finally {
        if (mounted) setState(() => _sending = false);
      }
      if (!mounted) return;

      verified = await VerificationDialog.show(context, email: email);
      if (!mounted) return;
      if (verified) _verifiedEmail = email;
    }
    if (!verified) return;

    final ticket = await Navigator.push<TicketModel>(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPreferenceScreen(
          draft: widget.draft,
          onConfirmBooking: widget.onConfirmBooking,
        ),
      ),
    );
    // الحجز تم: نرجّع التذكرة لشاشة الحجز
    if (ticket != null && mounted) Navigator.pop(context, ticket);
  }

  void _pickDialCode() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF171717),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            for (final c in _dialCountries)
              ListTile(
                leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
                title: Text(
                  c.label,
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: Text(
                  c.dialCode!,
                  style: const TextStyle(
                    color: _gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () {
                  setState(() => _dial = c);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _phoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CheckoutLabel('Mobile Number'),
        Container(
          decoration: checkoutBoxDecoration(error: _phoneErr != null),
          child: Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickDialCode,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Text(_dial.flag, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(
                        _dial.dialCode ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        color: _gold,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              Container(width: 1, height: 24, color: const Color(0x33E6B84A)),
              Expanded(
                child: TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                    LengthLimitingTextInputFormatter(14),
                  ],
                  onChanged: (_) {
                    if (_phoneErr != null) setState(() => _phoneErr = null);
                  },
                  cursorColor: _gold,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    hintText: '100 123 4567',
                    hintStyle: TextStyle(color: Color(0xFF6E6E6E)),
                  ),
                ),
              ),
            ],
          ),
        ),
        CheckoutError(_phoneErr),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            children: [
              const CheckoutStepper(current: 2),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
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
                            TextSpan(text: 'Contact '),
                            TextSpan(
                              text: 'details',
                              style: TextStyle(color: _gold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "We'll send your 4-digit verification code, booking "
                            'confirmation, and QR tickets to these details.',
                        style: TextStyle(
                          color: Color(0xFFB0B0B0),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 22),
                      CheckoutField(
                        label: 'Full Name',
                        hint: 'Name as it appears on ID / Passport',
                        icon: Icons.person_outline,
                        controller: _name,
                        errorText: _nameErr,
                        capitalization: TextCapitalization.words,
                        onChanged: () {
                          if (_nameErr != null) setState(() => _nameErr = null);
                        },
                      ),
                      const SizedBox(height: 18),
                      CheckoutField(
                        label: 'Email Address',
                        hint: 'name@example.com',
                        icon: Icons.mail_outline,
                        controller: _email,
                        errorText: _emailErr,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: () {
                          if (_emailErr != null) {
                            setState(() => _emailErr = null);
                          }
                        },
                      ),
                      const SizedBox(height: 18),
                      _phoneField(),
                      const SizedBox(height: 18),
                      VisitDropdownField<ApiCountry>(
                        label: 'Nationality',
                        placeholder: 'Select your nationality',
                        icon: Icons.public,
                        options: _countries,
                        value: _nationality,
                        labelOf: (c) => c.label,
                        onChanged: (c) => setState(() {
                          _nationality = c;
                          _natErr = null;
                          // كود الموبايل يتبع الجنسية (لسه ينفع يتغير)
                          if (c != null && c.dialCode != null) _dial = c;
                        }),
                      ),
                      CheckoutError(_natErr),
                      const SizedBox(height: 18),
                      Container(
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
                            Icon(Icons.info_outline, size: 16, color: _gold),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Please ensure your email is accurate — an OTP '
                                    'verification code will be sent before checkout.',
                                style: TextStyle(
                                  color: Color(0xFFD0D0D0),
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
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
                      label: 'Verify Email & Continue',
                      onPressed: _verifyAndContinue,
                      loading: _sending,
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
}