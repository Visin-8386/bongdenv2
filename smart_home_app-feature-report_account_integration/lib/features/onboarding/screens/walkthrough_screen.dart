import 'package:flutter/material.dart';
import 'package:smart_home_app/features/onboarding/screens/welcome_screen.dart';

class WalkthroughScreen extends StatefulWidget {
  const WalkthroughScreen({super.key});

  @override
  State<WalkthroughScreen> createState() => _WalkthroughScreenState();
}

class _WalkthroughScreenState extends State<WalkthroughScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  final List<_WalkthroughPageData> _pages = const [
    _WalkthroughPageData(
      title: 'Empower Your Home,\nSimplify Your Life',
      description:
          'Transform your living space into a smarter,\nmore connected home with Smartify.\nAll at your fingertips.',
      previewImagePath: 'figma/45_Light_home - connected devices 1.png',
    ),
    _WalkthroughPageData(
      title: 'Effortless Control,\nAutomate, & Secure',
      description:
          'Smartify empowers you to control your\ndevices and automate your routines.\nYour home adapts to your needs.',
      previewImagePath: 'figma/53_Light_smart scenes - automation.png',
    ),
    _WalkthroughPageData(
      title: 'Efficiency that Saves,\nComfort that Lasts.',
      description:
          'Track energy usage and build better habits\nfor comfort and efficiency with\nclear visual insights.',
      previewImagePath: 'figma/99_Light_reports.png',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSkip() {
    _controller.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _onContinue() {
    if (_currentIndex < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentIndex];

    return Scaffold(
      body: ClipRect(
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: 430,
              height: 932,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(color: Color(0xFF3F57E8)),
                  ),
                  const Positioned(
                    top: 12,
                    left: 24,
                    right: 24,
                    child: _TopStatusBar(),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 52,
                    bottom: 340,
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _pages.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Center(
                          child: _IPhonePreviewFrame(
                            imagePath: _pages[index].previewImagePath,
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 470,
                    child: _BottomPanel(
                      title: page.title,
                      description: page.description,
                      currentIndex: _currentIndex,
                      pageCount: _pages.length,
                      onSkip: _onSkip,
                      onContinue: _onContinue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopStatusBar extends StatelessWidget {
  const _TopStatusBar();

  @override
  Widget build(BuildContext context) {
    return Row();
  }
}

class _IPhonePreviewFrame extends StatelessWidget {
  const _IPhonePreviewFrame({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 370,
      height: 518,
      decoration: BoxDecoration(
        color: const Color(0xFF0F1014),
        borderRadius: BorderRadius.circular(58),
        border: Border.all(color: const Color(0xFF2A2C31), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.30),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 126,
                  height: 30,
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.title,
    required this.description,
    required this.currentIndex,
    required this.pageCount,
    required this.onSkip,
    required this.onContinue,
  });

  final String title;
  final String description;
  final int currentIndex;
  final int pageCount;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _TopArcClipper(),
      child: Container(
        color: const Color(0xFFF7F7F8),
        child: Column(
          children: [
            const SizedBox(height: 118),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 54 / 2,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1C1C1F),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 40 / 2,
                color: Color(0xFF4A4A4E),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pageCount,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: currentIndex == index ? 34 / 2 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: currentIndex == index
                        ? const Color(0xFF4159E6)
                        : const Color(0xFFD7D7DC),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
            const Spacer(),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE6E6EA)),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: currentIndex < pageCount - 1
                  ? Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed: onSkip,
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: const Color(0xFFE6E8F5),
                                foregroundColor: const Color(0xFF4159E6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: const Text('Skip'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed: onContinue,
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: const Color(0xFF4159E6),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: const Text('Continue'),
                            ),
                          ),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: onContinue,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFF4159E6),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Let\'s Get Started'),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 54);
    path.quadraticBezierTo(size.width * 0.50, 136, size.width, 54);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _WalkthroughPageData {
  const _WalkthroughPageData({
    required this.title,
    required this.description,
    required this.previewImagePath,
  });

  final String title;
  final String description;
  final String previewImagePath;
}
