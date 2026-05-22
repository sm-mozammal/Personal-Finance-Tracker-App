import 'dart:math';

import 'package:flutter/material.dart';

class ProgressRing extends StatefulWidget {
  final double progress;
  final Color color;
  final double strokeWidth;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.color,
    this.strokeWidth = 10,
  });

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RingPainter(
        progress: widget.progress,
        color: widget.color,
        strokeWidth: widget.strokeWidth,
        animation: _controller,
      ),
      child: const SizedBox(width: 80, height: 80),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;
  final Animation<double> animation;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.35;
    final t = Curves.easeOutCubic.transform(animation.value);
    final sweep = (progress.clamp(0.0, 1.0) * t) * (pi * 2);

    final backgroundPaint =
        Paint()
          ..color = color.withValues(alpha:0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth;

    final foregroundPaint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, backgroundPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweep,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
