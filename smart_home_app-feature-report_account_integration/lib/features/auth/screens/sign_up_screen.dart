import 'package:flutter/material.dart';
import 'package:smart_home_app/app.dart';
import 'package:smart_home_app/core/repositories/auth_repository.dart';
import 'package:smart_home_app/features/auth/screens/setup_flow_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool isAgreed = false;
  bool obscurePassword = true;
  bool _isLoading = false;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!isAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to Terms & Conditions.')),
      );
      return;
    }

    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password.')),
      );
      return;
    }

    // Validate email format
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );
      return;
    }

    if (_isLoading) {
      return;
    }
    setState(() {
      _isLoading = true;
    });

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _SignUpLoadingDialog(),
    );

    try {
      final fullName = email.split('@').first;
      final success = await AuthRepository.instance.register(
        email: email,
        password: password,
        fullName: fullName,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop();

      if (success) {
        _goToNextScreen();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AuthRepository.instance.lastError ?? 'Registration failed. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _goToNextScreen() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SetupFlowScreen()),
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
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back, size: 26),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Join Smartify Today 👤',
                      style: TextStyle(
                        fontSize: 44 / 2,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Join Smartify, Your Gateway to Smart Living.',
                      style: TextStyle(fontSize: 17, color: Color(0xFF464646)),
                    ),
                    const SizedBox(height: 34),
                    const Text(
                      'Email',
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
                    const SizedBox(height: 22),
                    const Text(
                      'Password',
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
                      obscureText: obscurePassword,
                      trailing: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 22,
                          color: const Color(0xFF1F1F1F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: Checkbox(
                            value: isAgreed,
                            activeColor: const Color(0xFF3F57E8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            side: const BorderSide(
                              color: Color(0xFF3F57E8),
                              width: 1.6,
                            ),
                            onChanged: (value) {
                              setState(() {
                                isAgreed = value ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 17,
                                color: Color(0xFF1F1F1F),
                              ),
                              children: [
                                TextSpan(text: 'I agree to Smartify '),
                                TextSpan(
                                  text: 'Terms & Conditions.',
                                  style: TextStyle(color: Color(0xFF3453E8)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 18,
                            color: Color(0xFF1F1F1F),
                          ),
                          children: [
                            const TextSpan(text: 'Already have an account?  '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: GestureDetector(
                                onTap: () => Navigator.of(
                                  context,
                                ).pushReplacementNamed(SmartifyApp.signInRoute),
                                child: const Text(
                                  'Sign in',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Color(0xFF3453E8),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Row(
                      children: [
                        Expanded(child: Divider(color: Color(0xFFDCDCDC))),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text('or', style: TextStyle(fontSize: 17)),
                        ),
                        Expanded(child: Divider(color: Color(0xFFDCDCDC))),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _SocialButton(
                      onPressed: _goToNextScreen,
                      label: 'Continue with Google',
                      leading: const Text(
                        'G',
                        style: TextStyle(
                          fontSize: 30 / 2,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFEA4335),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SocialButton(
                      onPressed: _goToNextScreen,
                      label: 'Continue with Apple',
                      leading: const Icon(
                        Icons.apple,
                        color: Colors.black,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              decoration: const BoxDecoration(
                color: Color(0xFFF4F4F6),
                border: Border(top: BorderSide(color: Color(0xFFE3E3E3))),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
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
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Sign up'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.onPressed,
    required this.label,
    required this.leading,
  });

  final VoidCallback onPressed;
  final String label;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFDADCE3)),
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(alignment: Alignment.centerLeft, child: leading),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF1F1F1F),
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignUpLoadingDialog extends StatelessWidget {
  const _SignUpLoadingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 64,
              height: 64,
              child: CircularProgressIndicator(
                strokeWidth: 6,
                color: Color(0xFF3F57E8),
                backgroundColor: Color(0x4D3F57E8),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Sign up...',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1F1F1F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
