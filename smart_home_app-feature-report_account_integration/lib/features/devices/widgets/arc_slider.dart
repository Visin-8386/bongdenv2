import 'dart:math' as math;

import 'package:flutter/material.dart';

class ArcSlider extends StatefulWidget {
  final double value; // 0.0 to 1.0
  final ValueChanged<double> onChanged;
  final Widget child;
  final List<Color> colors;
  final Color thumbColor;
  final bool fullTrackColor;
  final double size;

  const ArcSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.child,
    required this.colors,
    required this.thumbColor,
    this.fullTrackColor = false,
    this.size = 240,
  });

  @override
  State<ArcSlider> createState() => _ArcSliderState();
}

class _ArcSliderState extends State<ArcSlider> {
  void _handlePan(Offset localPosition, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    
    double angle = math.atan2(dy, dx);
    if (angle < 0) angle += 2 * math.pi;
    
    // Start angle: 135 degrees (3 * pi / 4)
    double relativeAngle = angle - (3 * math.pi / 4);
    if (relativeAngle < 0) relativeAngle += 2 * math.pi;
    
    // Sweep angle is 270 degrees (3 * pi / 2)
    double value = relativeAngle / (3 * math.pi / 2);
    if (value > 1.0) value = 1.0;
    
    // Gap handling
    if (relativeAngle > (3 * math.pi / 2) && relativeAngle < 2 * math.pi) {
      if (relativeAngle > 7 * math.pi / 4) {
        value = 0.0;
      } else {
        value = 1.0;
      }
    }
    
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final sliderSize = widget.size;
    return GestureDetector(
      onPanDown: (d) => _handlePan(d.localPosition, Size(sliderSize, sliderSize)),
      onPanUpdate: (d) => _handlePan(d.localPosition, Size(sliderSize, sliderSize)),
      child: SizedBox(
        width: sliderSize,
        height: sliderSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(sliderSize, sliderSize),
              painter: _ArcPainter(
                value: widget.value,
                colors: widget.colors,
                fullTrackColor: widget.fullTrackColor,
              ),
            ),
            widget.child,
            _buildThumb(),
          ],
        ),
      ),
    );
  }

  Widget _buildThumb() {
    final startAngle = 3 * math.pi / 4;
    final sweepAngle = 3 * math.pi / 2;
    final currentAngle = startAngle + (widget.value * sweepAngle);
    
    final radius = widget.size / 2 - 20;
    final dx = radius * math.cos(currentAngle);
    final dy = radius * math.sin(currentAngle);

    return Transform.translate(
      offset: Offset(dx, dy),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: widget.thumbColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ]
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double value;
  final List<Color> colors;
  final bool fullTrackColor;

  _ArcPainter({required this.value, required this.colors, required this.fullTrackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;
    final rect = Rect.fromCircle(center: center, radius: radius);
    
    final bgPaint = Paint()
      ..color = const Color(0xFFF3F4F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round;

    final startAngle = 3 * math.pi / 4;
    final sweepAngle = 3 * math.pi / 2;

    if (!fullTrackColor) {
      canvas.drawArc(rect, startAngle, sweepAngle, false, bgPaint);
    }

    if (colors.isNotEmpty) {
      final fgPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round;

      if (colors.length == 1) {
        fgPaint.color = colors.first;
      } else {
        fgPaint.shader = SweepGradient(
          colors: colors,
          startAngle: 0.0,
          endAngle: math.pi * 2,
          transform: GradientRotation(startAngle),
        ).createShader(rect);
      }

      final drawSweep = fullTrackColor ? sweepAngle : value * sweepAngle;
      canvas.drawArc(rect, startAngle, drawSweep, false, fgPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) => 
    oldDelegate.value != value || oldDelegate.fullTrackColor != fullTrackColor || oldDelegate.colors != colors;
}
