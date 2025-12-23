import 'dart:math' as math;
import 'package:flutter/material.dart';

class WavyCircularProgressIndicator extends StatefulWidget {
  final double value;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;
  final double amplitude;
  final int frequency;
  final bool hasWavyTrack;
  final bool shouldAnimate;

  const WavyCircularProgressIndicator({
    super.key,
    required this.value,
    this.color = Colors.white,
    this.backgroundColor = Colors.white10,
    this.strokeWidth = 16,
    this.amplitude = 4.0,
    this.frequency = 60,
    this.hasWavyTrack = false,
    this.shouldAnimate = true,
  });

  @override
  State<WavyCircularProgressIndicator> createState() =>
      _WavyCircularProgressIndicatorState();
}

class _WavyCircularProgressIndicatorState
    extends State<WavyCircularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    if (widget.shouldAnimate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(WavyCircularProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldAnimate != oldWidget.shouldAnimate) {
      if (widget.shouldAnimate) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _WavyCirclePainter(
            value: widget.value,
            color: widget.color,
            backgroundColor: widget.backgroundColor,
            strokeWidth: widget.strokeWidth,
            amplitude: widget.amplitude,
            frequency: widget.frequency,
            phase: _controller.value * 2 * math.pi,
            hasWavyTrack: widget.hasWavyTrack,
          ),
        );
      },
    );
  }
}

class _WavyCirclePainter extends CustomPainter {
  final double value;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;
  final double amplitude;
  final int frequency;
  final double phase;
  final bool hasWavyTrack;

  _WavyCirclePainter({
    required this.value,
    required this.color,
    required this.backgroundColor,
    required this.strokeWidth,
    required this.amplitude,
    required this.frequency,
    required this.phase,
    required this.hasWavyTrack,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius =
        math.min(size.width, size.height) / 2 - strokeWidth - amplitude;

    final trackPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw Track
    if (hasWavyTrack) {
      _drawWavyArc(canvas, center, radius, 1.0, trackPaint, isTrack: true);
    } else {
      // Logic for shrinking track with DUAL GAPS:
      // 1. If progress is EXACTLY 0 (Start), draw full circle.
      // 2. Otherwise, draw track with gaps at BOTH ends:
      //    - Start Gap: separation from moving wave head (value + gap)
      //    - End Gap: separation from fixed wave start at top (1.0 - gap)

      const double gap = 0.03; // Reduced gap to 3%

      if (value == 0) {
        canvas.drawCircle(center, radius, trackPaint);
      } else {
        // Calculate track start and end with gaps
        final trackStartValue = value + gap;
        final trackEndValue = 1.0 - gap;

        if (trackStartValue < trackEndValue) {
          final startAngle = -math.pi / 2 + (trackStartValue * 2 * math.pi);

          // Sweep is the difference between end and start
          final sweepAngle = (trackEndValue - trackStartValue) * 2 * math.pi;

          canvas.drawArc(
            Rect.fromCircle(center: center, radius: radius),
            startAngle,
            sweepAngle,
            false,
            trackPaint,
          );
        }
      }
    }

    // Draw Progress
    _drawWavyArc(canvas, center, radius, value, progressPaint, isTrack: false);
  }

  void _drawWavyArc(
      Canvas canvas, Offset center, double radius, double pct, Paint paint,
      {bool isTrack = false}) {
    if (pct <= 0) return;

    final path = Path();
    final startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * pct;
    final endAngle = startAngle + sweepAngle;

    // Resolution: How many steps per circle?
    // We need enough steps to make the sine wave look smooth.
    // Roughly 4 steps per wave period?
    // Total waves = frequency. Total segments = frequency * 8.
    final steps = frequency * 8;

    // Only simulate steps covered by the progress
    final stepsToDraw = (steps * pct).ceil();

    for (int i = 0; i <= stepsToDraw; i++) {
      // Calculate normalized position (0.0 to 1.0) along standard circle
      // Note: We clamp i to exact progress for the last segment
      double progress = i / steps;
      if (progress > pct) progress = pct; // Clamp to exact end

      final currentAngle = startAngle + (progress * 2 * math.pi);

      // Ensure we strictly stop at endAngle if this is the progress line
      if (!isTrack && currentAngle > endAngle) break;

      // Sine wave modulation
      // Radius r = BaseR + Amplitude * sin(Frequency * angle + Phase)
      // We use currentAngle for frequency so ripples align around the circle
      final waveOffset = amplitude * math.sin(frequency * currentAngle + phase);
      final r = radius + waveOffset;

      final x = center.dx + r * math.cos(currentAngle);
      final y = center.dy + r * math.sin(currentAngle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavyCirclePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.phase != phase ||
        oldDelegate.color != color ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
