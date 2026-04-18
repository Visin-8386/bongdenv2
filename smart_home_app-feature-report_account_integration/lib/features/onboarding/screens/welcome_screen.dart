import 'package:flutter/material.dart';
import 'package:smart_home_app/app.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          child: Column(
            children: [
              const SizedBox(height: 46),
              const _BrandLogo(),
              const SizedBox(height: 28),
              const Text(
                "Let's Get Started!",
                style: TextStyle(
                  fontSize: 44 / 2,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F1F1F),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Let's dive in into your account",
                style: TextStyle(fontSize: 34 / 2, color: Color(0xFF4A4A4A)),
              ),
              const SizedBox(height: 34),
              _SocialButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(SmartifyApp.signUpRoute);
                },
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
                onPressed: () {
                  Navigator.of(context).pushNamed(SmartifyApp.signUpRoute);
                },
                label: 'Continue with Apple',
                leading: const Icon(Icons.apple, color: Colors.black, size: 22),
              ),
              const SizedBox(height: 14),
              _SocialButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(SmartifyApp.signUpRoute);
                },
                label: 'Continue with Facebook',
                leading: const Icon(
                  Icons.facebook,
                  color: Color(0xFF1D9BF0),
                  size: 22,
                ),
              ),
              const SizedBox(height: 14),
              _SocialButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(SmartifyApp.signUpRoute);
                },
                label: 'Continue with Twitter',
                leading: const Icon(
                  Icons.alternate_email,
                  color: Color(0xFF1D9BF0),
                  size: 20,
                ),
              ),
              const SizedBox(height: 46),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(SmartifyApp.signUpRoute);
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFF4159E6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Sign up'),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(SmartifyApp.signInRoute);
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFFE1E3EE),
                    foregroundColor: const Color(0xFF3453E8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Sign in'),
                ),
              ),
              const SizedBox(height: 52),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Privacy Policy',
                    style: TextStyle(fontSize: 16, color: Color(0xFF4A4A4A)),
                  ),
                  SizedBox(width: 10),
                  Text(
                    '·',
                    style: TextStyle(fontSize: 16, color: Color(0xFF4A4A4A)),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Terms of Service',
                    style: TextStyle(fontSize: 16, color: Color(0xFF4A4A4A)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ],
          ),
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
      height: 56,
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

class _BrandLogo extends StatelessWidget {
  const _BrandLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 76,
      decoration: const ShapeDecoration(
        color: Color(0xFF4159E6),
        shape: _PentagonBorder(),
      ),
      child: const Center(
        child: Icon(Icons.wifi_rounded, color: Colors.white, size: 34),
      ),
    );
  }
}

class _PentagonBorder extends ShapeBorder {
  const _PentagonBorder();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect, textDirection: textDirection);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final topCenter = Offset(rect.center.dx, rect.top);
    final rightUpper = Offset(rect.right, rect.top + rect.height * 0.27);
    final rightLower = Offset(rect.left + rect.width * 0.92, rect.bottom);
    final leftLower = Offset(rect.left + rect.width * 0.08, rect.bottom);
    final leftUpper = Offset(rect.left, rect.top + rect.height * 0.27);

    return Path()
      ..moveTo(topCenter.dx, topCenter.dy)
      ..quadraticBezierTo(
        rect.left + rect.width * 0.80,
        rect.top + rect.height * 0.08,
        rightUpper.dx,
        rightUpper.dy,
      )
      ..quadraticBezierTo(
        rect.right,
        rect.bottom - rect.height * 0.08,
        rightLower.dx,
        rightLower.dy,
      )
      ..quadraticBezierTo(
        rect.center.dx,
        rect.bottom + rect.height * 0.02,
        leftLower.dx,
        leftLower.dy,
      )
      ..quadraticBezierTo(
        rect.left,
        rect.bottom - rect.height * 0.08,
        leftUpper.dx,
        leftUpper.dy,
      )
      ..quadraticBezierTo(
        rect.left + rect.width * 0.20,
        rect.top + rect.height * 0.08,
        topCenter.dx,
        topCenter.dy,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}
