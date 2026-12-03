import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:athaar_app/api/otp_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// نافذة "Enter Verification Code" (4 أرقام). بترجّع true لو الكود صح.
class VerificationDialog extends StatefulWidget {
  final String email;
  const VerificationDialog({super.key, required this.email});

  static Future<bool> show(BuildContext context, {required String email}) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black38,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: VerificationDialog(email: email),
      ),
    );
    return ok ?? false;
  }

  @override
  State<VerificationDialog> createState() => _VerificationDialogState();
}

class _VerificationDialogState extends State<VerificationDialog> {
  static const _gold = Color(0xFFE6B84A);
  static const _resendSeconds = 45;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = _resendSeconds;
  String? _error;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _error = null));
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) {
        t.cancel();
      }
      if (mounted) setState(() => _seconds = _seconds > 0 ? _seconds - 1 : 0);
    });
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    await OtpService.instance.sendCode(widget.email);
    if (!mounted) return;
    _controller.clear();
    setState(() => _resending = false);
    _startTimer();
  }

  void _confirm() {
    final code = _controller.text;
    if (code.length < 4) {
      setState(() => _error = 'Please enter the 4-digit code');
      return;
    }
    if (OtpService.instance.verify(widget.email, code)) {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = 'Incorrect or expired code');
    }
  }

  String get _timeLabel {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text;
    final devCode = OtpService.instance.debugCode;

    return Dialog(
      backgroundColor: const Color(0xFF0D0D0D),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0x80E6B84A)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context, false),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0x26E6B84A),
                  ),
                  child: const Icon(Icons.close, size: 16, color: _gold),
                ),
              ),
            ),
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x26E6B84A),
                border: Border.all(color: const Color(0x66E6B84A)),
              ),
              child: const Icon(Icons.mail_outline, color: _gold, size: 26),
            ),
            const SizedBox(height: 14),
            const Text(
              'Enter Verification Code',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "We've sent a 4-digit verification code to your email:",
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFB0B0B0), fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              widget.email,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _gold,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            // 4 صناديق للعرض + حقل مخفي فوقهم بيستقبل الكتابة
            SizedBox(
              height: 56,
              child: Stack(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final active = i == text.length && text.length < 4;
                      return Container(
                        width: 52,
                        height: 56,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF171717),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _error != null
                                ? const Color(0xFFE5484D)
                                : active
                                ? _gold
                                : const Color(0x33E6B84A),
                            width: active ? 1.6 : 1,
                          ),
                        ),
                        child: Text(
                          i < text.length ? text[i] : '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }),
                  ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        showCursor: false,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(color: Color(0xFFE5484D), fontSize: 12),
              ),
            ],
            const SizedBox(height: 14),
            if (_seconds > 0)
              Text.rich(
                TextSpan(
                  style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 12),
                  children: [
                    const TextSpan(text: "Didn't receive OTP? "),
                    TextSpan(
                      text: 'Resend in $_timeLabel',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
            else
              GestureDetector(
                onTap: _resending ? null : _resend,
                child: Text(
                  _resending ? 'Sending...' : 'Resend code',
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (kDebugMode && devCode != null) ...[
              const SizedBox(height: 8),
              Text(
                'DEV ONLY – code: $devCode',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0x66E6B84A)),
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _confirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Confirm & Continue',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}