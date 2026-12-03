
import 'dart:async';

import 'package:athaar_app/home/auth/forget_password/reset_password_screen.dart';
import 'package:athaar_app/home/auth/models/password_service.dart';
import 'package:athaar_app/providers/app_theme_provider.dart';
import 'package:athaar_app/utils/app_colors.dart';
import 'package:athaar_app/utils/app_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;

  const OtpVerificationScreen({
    super.key,
    required this.email,
  });

  @override
  State<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState
    extends State<OtpVerificationScreen> {
  static const Color gold = Color(0xFFD4AF37);

  final List<TextEditingController> controllers =
  List.generate(4, (_) => TextEditingController());

  final List<FocusNode> focusNodes =
  List.generate(4, (_) => FocusNode());

  Timer? timer;

  int secondsRemaining = 30;

  bool isLoading = false;
  bool isResending = false;

  String? errorMessage;
  int? attemptsLeft;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer([int seconds = 30]) {
    timer?.cancel();

    if (!mounted) return;

    setState(() {
      secondsRemaining = seconds;
    });

    timer = Timer.periodic(
      const Duration(seconds: 1),
          (t) {
        if (!mounted) {
          t.cancel();
          return;
        }

        if (secondsRemaining <= 1) {
          t.cancel();
          setState(() {
            secondsRemaining = 0;
          });
        } else {
          setState(() {
            secondsRemaining--;
          });
        }
      },
    );
  }

  String get enteredCode =>
      controllers.map((controller) => controller.text).join();

  void onCodeChanged(String value, int index) {
    if (!mounted) return;

    setState(() {
      errorMessage = null;
      attemptsLeft = null;
    });

    // Handle pasting the complete OTP.
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');

      for (int i = 0; i < 4; i++) {
        controllers[i].text =
        i < digits.length ? digits[i] : '';
      }

      if (digits.length >= 4) {
        FocusScope.of(context).unfocus();
      } else {
        focusNodes[digits.length].requestFocus();
      }

      setState(() {});
      return;
    }

    if (value.isNotEmpty && index < 3) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    if (enteredCode.length == 4) {
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> verifyCode() async {
    final code = enteredCode;

    if (code.length != 4) {
      setState(() {
        errorMessage = 'Please enter the 4-digit code';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await PasswordService.verifyOtp(
        email: widget.email,
        code: code,
      );

      final resetToken = response['resetToken']?.toString();

      if (resetToken == null || resetToken.isEmpty) {
        throw Exception('Invalid verification response');
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(
            email: widget.email,
            resetToken: resetToken,
          ),
        ),
      );
    } on PasswordApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;
        attemptsLeft = e.attemptsLeft;
      });

      if (e.statusCode == 429) {
        for (final controller in controllers) {
          controller.clear();
        }

        focusNodes[0].requestFocus();
        startTimer();
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage =
        'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> resendCode() async {
    if (secondsRemaining > 0 || isResending) return;

    setState(() {
      isResending = true;
      errorMessage = null;
    });

    try {
      await PasswordService.sendOtp(email: widget.email);

      if (!mounted) return;

      for (final controller in controllers) {
        controller.clear();
      }

      focusNodes[0].requestFocus();

      setState(() {
        attemptsLeft = null;
      });

      startTimer();
    } on PasswordApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;
      });

      if (e.retryAfter != null && e.retryAfter! > 0) {
        startTimer(e.retryAfter!);
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage =
        'Could not resend code. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isResending = false;
        });
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();

    for (final controller in controllers) {
      controller.dispose();
    }

    for (final node in focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  Widget buildOtpField({
    required int index,
    required bool isDark,
    required Color textColor,
    required Color fieldColor,
    required Color borderColor,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: SizedBox(
          height: 75,
          child: TextField(
            controller: controllers[index],
            focusNode: focusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 4,
            style: TextStyle(
              color: textColor,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
            inputFormatters: const [],
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: fieldColor,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: gold,
                  width: 1.5,
                ),
              ),
            ),
            onChanged: (value) => onCodeChanged(value, index),
          ),
        ),
      ),
    );
  }

  @override

  @override
  Widget build(BuildContext context) {
    final isDark =
    Provider.of<AppThemeProvider>(context).isDarkMode();

    final backgroundColor = isDark
        ? AppColors.blackColor
        : AppColors.beigeDesertColor;

    final textColor = isDark ? Colors.white : Colors.black;

    final secondaryTextColor =
    isDark ? Colors.white60 : Colors.black54;

    final fieldColor =
    isDark ? const Color(0xFF22272B) : Colors.white;

    final borderColor =
    isDark ? Colors.white12 : const Color(0xFFD8CBB0);

    final buttonTextColor =
    isDark ? Colors.black : Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: textColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 25,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                AppImage.logoAthar,
                width: 175,
                height: 125,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Text(
                    'ATHAR',
                    style: TextStyle(
                      color: gold,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 5,
                    ),
                  );
                },
              ),

              const SizedBox(height: 50),

              Text(
                'Verify Your Email',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Enter the 4-digit verification code sent to',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                widget.email,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 40),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                      ),
                      child: SizedBox(
                        height: 80,
                        child: TextField(
                          controller: controllers[index],
                          focusNode: focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                          inputFormatters: const [],
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: fieldColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: BorderSide(
                                color: borderColor,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: BorderSide(
                                color: borderColor,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: const BorderSide(
                                color: gold,
                                width: 1.5,
                              ),
                            ),
                          ),
                          onChanged: (value) =>
                              onCodeChanged(value, index),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              if (errorMessage != null) ...[
                const SizedBox(height: 18),

                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 13,
                  ),
                ),

                if (attemptsLeft != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    '$attemptsLeft attempts remaining',
                    style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],

              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isLoading ? null : verifyCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: buttonTextColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: buttonTextColor,
                      strokeWidth: 2.5,
                    ),
                  )
                      : const Text(
                    'Verify Code',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive the code? ",
                    style: TextStyle(
                      color: secondaryTextColor,
                    ),
                  ),

                  GestureDetector(
                    onTap: secondsRemaining == 0 && !isResending
                        ? resendCode
                        : null,
                    child: Text(
                      isResending
                          ? 'Sending...'
                          : secondsRemaining > 0
                          ? 'Resend in 00:${secondsRemaining.toString().padLeft(2, '0')}'
                          : 'Resend Code',
                      style: TextStyle(
                        color: secondsRemaining == 0
                            ? gold
                            : secondaryTextColor,
                        fontWeight: FontWeight.bold,
                      ),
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
