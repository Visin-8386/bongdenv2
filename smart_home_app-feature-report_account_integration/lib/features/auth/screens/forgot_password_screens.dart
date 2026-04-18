import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_routes.dart';

// --- Shared UI Components ---

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hint,
    required this.leading,
    this.keyboardType,
    this.obscureText = false,
    this.trailing,
  });

  final TextEditingController controller;
  final String hint;
  final Widget leading;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 66,
      decoration: BoxDecoration(
        color: const Color(0xFFEFEFF2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: leading,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 46),
          suffixIcon: trailing,
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF8A8A8A),
            fontSize: 32 / 2,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 20),
        ),
      ),
    );
  }
}

class _TopBackButton extends StatelessWidget {
  const _TopBackButton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back, size: 26, color: Color(0xFF1F1F1F)),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
      decoration: const BoxDecoration(
        color: Color(0xFFF4F4F6),
        border: Border(top: BorderSide(color: Color(0xFFE3E3E3))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: const Color(0xFF3F57E8),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

// --- Screen 1: Forgot Password ---

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController(
    text: 'andrew.ainsley@yourdomain.com',
  );

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const OtpCodeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _TopBackButton(),
                    const SizedBox(height: 26),
                    const Text(
                      'Forgot Your Password? 🔑',
                      style: TextStyle(
                        fontSize: 44 / 2,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'We\'ve got you covered. Enter your registered\nemail to reset your password. We will send an\nOTP code to your email for the next steps.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF464646),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 34),
                    const Text(
                      'Your Registered Email',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _InputField(
                      controller: emailController,
                      hint: 'Email',
                      leading: const Icon(Icons.mail_outline, size: 22),
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              ),
            ),
            _BottomButton(label: 'Send OTP Code', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

// --- Screen 2: OTP Code ---

class OtpCodeScreen extends StatefulWidget {
  const OtpCodeScreen({super.key});

  @override
  State<OtpCodeScreen> createState() => _OtpCodeScreenState();
}

class _OtpCodeScreenState extends State<OtpCodeScreen> {
  String otpCode = '745';
  int timerSeconds = 56;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timerSeconds > 0) {
        setState(() {
          timerSeconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onNumTap(String num) {
    if (otpCode.length < 4) {
      setState(() {
        otpCode += num;
      });
      if (otpCode.length == 4) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const SecureAccountScreen(),
            ),
          );
        });
      }
    }
  }

  void _onBackspace() {
    if (otpCode.isNotEmpty) {
      setState(() {
        otpCode = otpCode.substring(0, otpCode.length - 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _TopBackButton(),
                    const SizedBox(height: 26),
                    const Text(
                      'Enter OTP Code 🔐',
                      style: TextStyle(
                        fontSize: 44 / 2,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Please check your email inbox for a message\nfrom Smartify. Enter the one-time verification\ncode below.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF464646),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 34),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        final isActive = index == otpCode.length;
                        final isFilled = index < otpCode.length;
                        final char = isFilled ? otpCode[index] : '';

                        return Container(
                          width: 68,
                          height: 68,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white
                                : const Color(0xFFEFEFF2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isActive
                                  ? const Color(0xFF3F57E8)
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            char,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F1F1F),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 36),
                    Center(
                      child: Text.rich(
                        TextSpan(
                          text: 'You can resend the code in ',
                          style: const TextStyle(
                            color: Color(0xFF8A8A8A),
                            fontSize: 16,
                          ),
                          children: [
                            TextSpan(
                              text: '$timerSeconds',
                              style: const TextStyle(
                                color: Color(0xFF3F57E8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' seconds'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: timerSeconds == 0
                            ? () {
                                setState(() {
                                  timerSeconds = 56;
                                  _startTimer();
                                });
                              }
                            : null,
                        child: Text(
                          'Resend code',
                          style: TextStyle(
                            color: timerSeconds == 0
                                ? const Color(0xFF3F57E8)
                                : const Color(0xFFB4B4B4),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Custom Keypad
            Container(
              padding: const EdgeInsets.fromLTRB(40, 16, 40, 30),
              decoration: const BoxDecoration(
                color: Color(0xFFF9F9FA),
                border: Border(top: BorderSide(color: Color(0xFFE3E3E3))),
              ),
              child: Column(
                children: [
                  _buildKeypadRow(['1', '2', '3']),
                  _buildKeypadRow(['4', '5', '6']),
                  _buildKeypadRow(['7', '8', '9']),
                  _buildKeypadRow(['*', '0', 'delete']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: keys.map((key) {
        if (key == '*') {
          return const SizedBox(
            width: 80,
            height: 60,
            child: Center(child: Text('*', style: TextStyle(fontSize: 28))),
          );
        } else if (key == 'delete') {
          return SizedBox(
            width: 80,
            height: 60,
            child: IconButton(
              onPressed: _onBackspace,
              icon: const Icon(
                Icons.backspace_outlined,
                color: Color(0xFF1F1F1F),
              ),
            ),
          );
        } else {
          return SizedBox(
            width: 80,
            height: 60,
            child: InkWell(
              onTap: () => _onNumTap(key),
              borderRadius: BorderRadius.circular(30),
              child: Center(
                child: Text(
                  key,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
              ),
            ),
          );
        }
      }).toList(),
    );
  }
}

// --- Screen 3: New Password ---

class SecureAccountScreen extends StatefulWidget {
  const SecureAccountScreen({super.key});

  @override
  State<SecureAccountScreen> createState() => _SecureAccountScreenState();
}

class _SecureAccountScreenState extends State<SecureAccountScreen> {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool obscureNew = true;
  bool obscureConfirm = true;

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const PasswordSuccessScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _TopBackButton(),
                    const SizedBox(height: 26),
                    const Text(
                      'Secure Your Account 🔒',
                      style: TextStyle(
                        fontSize: 44 / 2,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Almost there! Create a new password for your\nSmartify account to keep it secure. Remember\nto choose a strong and unique password.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF464646),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 34),
                    const Text(
                      'New Password',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _InputField(
                      controller: passwordController,
                      hint: 'Password',
                      leading: const Icon(Icons.lock_outline, size: 22),
                      obscureText: obscureNew,
                      trailing: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureNew = !obscureNew;
                          });
                        },
                        icon: Icon(
                          obscureNew
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 22,
                          color: const Color(0xFF1F1F1F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Confirm New Password',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _InputField(
                      controller: confirmPasswordController,
                      hint: 'Confirm Password',
                      leading: const Icon(Icons.lock_outline, size: 22),
                      obscureText: obscureConfirm,
                      trailing: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureConfirm = !obscureConfirm;
                          });
                        },
                        icon: Icon(
                          obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 22,
                          color: const Color(0xFF1F1F1F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _BottomButton(label: 'Save New Password', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

// --- Screen 4: Success ---

class PasswordSuccessScreen extends StatelessWidget {
  const PasswordSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 130,
                        height: 130,
                        decoration: const BoxDecoration(
                          color: Color(0xFF3F57E8),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 60,
                            height: 90,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: Color(0xFFEFEFF2),
                                child: Icon(
                                  Icons.person,
                                  color: Color(0xFF3F57E8),
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'You\'re All Set!',
                        style: TextStyle(
                          fontSize: 48 / 2,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F1F1F),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Your password has been successfully changed.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          color: Color(0xFF4A4A4A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _BottomButton(
              label: 'Go to Homepage',
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.home,
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
