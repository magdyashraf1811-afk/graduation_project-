
import 'package:athaar_app/home/auth/models/password_service.dart';
import 'package:athaar_app/providers/app_theme_provider.dart';
import 'package:athaar_app/utils/app_colors.dart';
import 'package:athaar_app/utils/app_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String resetToken;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.resetToken,
  });

  @override
  State<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState
    extends State<ResetPasswordScreen> {

  final TextEditingController passwordController =
  TextEditingController();

  final TextEditingController confirmController =
  TextEditingController();

  bool isLoading = false;
  bool showPassword = false;
  bool showConfirmPassword = false;

  String? errorMessage;

  // Password validation
  bool get isValidPassword {
    final password = passwordController.text;

    return password.length >= 8 &&
        password.length <= 16 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[^a-zA-Z0-9]').hasMatch(password);
  }

  // Reset Password API
  Future<void> resetPassword() async {
    if (isLoading) return;
    final password = passwordController.text;
    final confirmPassword = confirmController.text;

    if (password.isEmpty || confirmPassword.isEmpty) {
      setState(() {
        errorMessage = 'Please fill in all fields.';
      });
      return;
    }

    if (!isValidPassword) {
      setState(() {
        errorMessage =
        'Password must be 8-16 characters, contain an uppercase letter and a symbol.';
      });
      return;
    }

    if (password != confirmPassword) {
      setState(() {
        errorMessage = 'Passwords do not match.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      await PasswordService.resetPassword(
        email: widget.email,
        resetToken: widget.resetToken,
        password: password,
        confirmPassword: confirmPassword,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).popUntil(
            (route) => route.isFirst,
      );

    } on PasswordApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;
      });

    } catch (e) {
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

  // Password Text Field
  Widget passwordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback toggleVisibility,
    required Color textColor,
    required Color fillColor,
    required Color borderColor,
  })

  {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        TextField(
          controller: controller,
          obscureText: isVisible,
          enableSuggestions: false,
          autocorrect: false,
          cursorColor: AppColors.goldAccentColor,

          style: TextStyle(
            color: textColor,
            fontSize: 15,
          ),

          onChanged: (_) {
            if (errorMessage != null) {
              setState(() {
                errorMessage = null;
              });
            }
          },

          decoration: InputDecoration(
            hintText: hint,

            hintStyle: TextStyle(
              color: textColor.withValues(alpha: 0.5),
            ),

            prefixIcon: const Icon(
              Icons.lock_outline,
              color: AppColors.goldAccentColor,
            ),

            // Visibility Button
            suffixIcon: IconButton(
              tooltip: isVisible
                  ? 'Hide password'
                  : 'Show password',

              onPressed: toggleVisibility,

              icon: Icon(
                isVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.goldAccentColor,
              ),
            ),

            filled: true,
            fillColor: fillColor,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: borderColor,
              ),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: borderColor,
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.goldAccentColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    // Listen to Theme Changes
    final isDark =
    context.watch<AppThemeProvider>().isDarkMode();

    // Theme Colors
    final backgroundColor = isDark
        ? AppColors.blackColor
        : AppColors.beigeDesertColor;

    final textColor = isDark
        ? AppColors.whiteColor
        : AppColors.blackColor;

    final secondaryTextColor = isDark
        ? AppColors.lightGrayColor
        : AppColors.blackColor.withValues(alpha: 0.7);

    final fieldColor = isDark
        ?AppColors.darkColor
        : AppColors.whiteColor;

    final borderColor = isDark
        ? AppColors.goldAccentColor
        : AppColors.beigeColor;

    final buttonTextColor =
    const Color(0xFF101D35);

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: textColor,
          ),

          onPressed: isLoading
              ? null
              : () => Navigator.pop(context),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 25,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ATHAR Logo - Centered
              Center(
                child:
                Image.asset(
                  AppImage.logoAthar,
                  width: 180,
                  height: 75,
                  fit: BoxFit.contain,

                  errorBuilder: (
                      context,
                      error,
                      stackTrace,
                      ) {
                    return const Text(
                      'ATHAR',
                      style: TextStyle(
                        color: AppColors.goldAccentColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 5,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 45),


              // Title
              Text(
                'Create New Password',
                style: TextStyle(
                  color: textColor,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // Description
              Text(
                'Your email has been verified. '
                    'Create a new secure password for your account.',
                style: TextStyle(
                  color: secondaryTextColor,
                  height: 1.6,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 35),

              // New Password
              passwordField(

                label: 'New Password',
                hint: 'Enter your new password',
                controller: passwordController,
                isVisible: showPassword,
                textColor: textColor,
                fillColor: fieldColor,
                borderColor: borderColor,

                toggleVisibility: () {
                  setState(() {
                    showPassword = !showPassword;
                  });
                },
              ),

              const SizedBox(height: 22),

              // Confirm Password
              passwordField(
                label: 'Confirm Password',
                hint: 'Confirm your password',
                controller: confirmController,
                isVisible: showConfirmPassword,
                textColor: textColor,
                fillColor: fieldColor,
                borderColor: borderColor,

                toggleVisibility: () {
                  setState(() {
                    showConfirmPassword =
                    !showConfirmPassword;
                  });
                },
              ),

              const SizedBox(height: 18),

              // Password Requirements
              const Text(
                'Password requirements:',
                style: TextStyle(
                  color: AppColors.goldAccentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                '• 8 to 16 characters\n'
                    '• At least one uppercase letter\n'
                    '• At least one special symbol',

                style: TextStyle(
                  color: secondaryTextColor,
                  height: 1.8,
                  fontSize: 13,
                ),
              ),

              // Error Message
              if (errorMessage != null) ...[
                const SizedBox(height: 15),

                Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 13,
                  ),
                ),
              ],

              const SizedBox(height: 30),

              // Reset Password Button
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : resetPassword,

                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    AppColors.goldAccentColor,

                    foregroundColor: buttonTextColor,

                    disabledBackgroundColor:
                    AppColors.goldAccentColor
                        .withValues(alpha: 0.5),

                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                  ),

                  child: isLoading
                      ? CircularProgressIndicator(
                    color: buttonTextColor,
                  )
                      : const Text(
                    'Reset Password',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
