import 'package:flutter/material.dart';
import 'package:smart_home_app/features/account_settings/home_management/screens/join_home_code_screen.dart';

class JoinHomeScanScreen extends StatelessWidget {
  const JoinHomeScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3E2723),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Join a Home',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background - simulated camera view with brick wall texture
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF5D4037),
                  Color(0xFF3E2723),
                  Color(0xFF4E342E),
                  Color(0xFF3E2723),
                ],
              ),
            ),
          ),
          // Brick pattern overlay
          Positioned.fill(
            child: CustomPaint(
              painter: _BrickPatternPainter(),
            ),
          ),
          // Semi-transparent overlay
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.3),
            ),
          ),
          // Main content
          Column(
            children: [
              const Spacer(flex: 2),
              // QR Scanner frame
              Center(
                child: Container(
                  width: 260,
                  height: 260,
                  child: Stack(
                    children: [
                      // White QR placeholder area
                      Center(
                        child: Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: _buildMockQRCode(),
                          ),
                        ),
                      ),
                      // Corner brackets
                      // Top left
                      Positioned(
                        top: 0,
                        left: 0,
                        child: _buildCornerBracket(topLeft: true),
                      ),
                      // Top right
                      Positioned(
                        top: 0,
                        right: 0,
                        child: _buildCornerBracket(topRight: true),
                      ),
                      // Bottom left
                      Positioned(
                        bottom: 0,
                        left: 0,
                        child: _buildCornerBracket(bottomLeft: true),
                      ),
                      // Bottom right
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: _buildCornerBracket(bottomRight: true),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 1),
              // "Can't scan the QR code?" text
              const Text(
                "Can't scan the QR code?",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              // "Enter the Invitation Code" button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const JoinHomeCodeScreen()),
                    );
                    if (result != null && context.mounted) {
                      Navigator.pop(context, result);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Center(
                      child: Text(
                        'Enter the Invitation Code',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Bottom bar with camera controls
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 22),
                    ),
                    // Shutter button
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Center(
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: Colors.white, size: 22),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCornerBracket({
    bool topLeft = false,
    bool topRight = false,
    bool bottomLeft = false,
    bool bottomRight = false,
  }) {
    return SizedBox(
      width: 40,
      height: 40,
      child: CustomPaint(
        painter: _CornerPainter(
          topLeft: topLeft,
          topRight: topRight,
          bottomLeft: bottomLeft,
          bottomRight: bottomRight,
        ),
      ),
    );
  }

  Widget _buildMockQRCode() {
    // Simple grid to simulate a QR code look
    return SizedBox(
      width: 180,
      height: 180,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 15,
          mainAxisSpacing: 1,
          crossAxisSpacing: 1,
        ),
        itemCount: 225,
        itemBuilder: (context, index) {
          // Create a pseudo-random pattern for QR code appearance
          final row = index ~/ 15;
          final col = index % 15;
          bool isBlack = false;

          // Position detection patterns (corners)
          if ((row < 5 && col < 5) || (row < 5 && col > 9) || (row > 9 && col < 5)) {
            if (row == 0 || row == 4 || col == 0 || col == 4 ||
                row == 0 || row == 4 || col == 10 || col == 14 ||
                row == 10 || row == 14 || col == 0 || col == 4) {
              isBlack = true;
            }
            if ((row >= 1 && row <= 3 && col >= 1 && col <= 3) ||
                (row >= 1 && row <= 3 && col >= 11 && col <= 13) ||
                (row >= 11 && row <= 13 && col >= 1 && col <= 3)) {
              isBlack = (row == 2 && col == 2) || (row == 2 && col == 12) || (row == 12 && col == 2);
            }
          } else {
            // Data pattern - use a simple hash for pseudo-randomness
            isBlack = ((row * 7 + col * 13 + row * col) % 3 == 0);
          }

          return Container(
            color: isBlack ? Colors.black : Colors.white,
          );
        },
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final bool topLeft;
  final bool topRight;
  final bool bottomLeft;
  final bool bottomRight;

  _CornerPainter({
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const length = 30.0;

    if (topLeft) {
      canvas.drawLine(const Offset(0, 0), const Offset(length, 0), paint);
      canvas.drawLine(const Offset(0, 0), const Offset(0, length), paint);
    }
    if (topRight) {
      canvas.drawLine(Offset(size.width, 0), Offset(size.width - length, 0), paint);
      canvas.drawLine(Offset(size.width, 0), Offset(size.width, length), paint);
    }
    if (bottomLeft) {
      canvas.drawLine(Offset(0, size.height), Offset(length, size.height), paint);
      canvas.drawLine(Offset(0, size.height), Offset(0, size.height - length), paint);
    }
    if (bottomRight) {
      canvas.drawLine(Offset(size.width, size.height), Offset(size.width - length, size.height), paint);
      canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - length), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BrickPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6D4C41).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    const brickHeight = 25.0;
    const brickWidth = 50.0;

    for (double y = 0; y < size.height; y += brickHeight) {
      final isOffset = (y ~/ brickHeight) % 2 == 1;
      final startX = isOffset ? -brickWidth / 2 : 0.0;

      for (double x = startX; x < size.width; x += brickWidth) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, brickWidth, brickHeight),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
