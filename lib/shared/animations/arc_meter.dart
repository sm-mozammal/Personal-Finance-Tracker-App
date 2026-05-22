import 'dart:math';

import 'package:flutter/material.dart';

class ArcMeter extends StatefulWidget {
  final double progress;
  final List<Color> gradient;
  final double strokeWidth;
  final double size;
  final String? label;
  final String? valueText;
  final Color? textColor;

  const ArcMeter({
    super.key,
    required this.progress,
    required this.gradient,
    this.strokeWidth = 14,
    this.size = 160,
    this.label,
    this.valueText,
    this.textColor,
  });

  @override
  State<ArcMeter> createState() => _ArcMeterState();
}

class _ArcMeterState extends State<ArcMeter>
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
  void didUpdateWidget(covariant ArcMeter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _ArcMeterPainter(
          progress: widget.progress,
          gradient: widget.gradient,
          strokeWidth: widget.strokeWidth,
          animation: _controller,
        ),
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Center(
            child: _ArcLabel(
              progress: widget.progress,
              label: widget.label,
              valueText: widget.valueText,
              textColor: widget.textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcLabel extends StatelessWidget {
  final double progress;
  final String? label;
  final String? valueText;
  final Color? textColor;

  const _ArcLabel({
    required this.progress,
    required this.label,
    required this.valueText,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress.clamp(0.0, 1.0) * 100).round();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          valueText ?? '$percent%',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(color: textColor),
        ),
        if (label != null) ...[
          const SizedBox(height: 4),
          Text(
            label!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: textColor?.withValues(alpha:0.8)),
          ),
        ],
      ],
    );
  }
}

class _ArcMeterPainter extends CustomPainter {
  final double progress;
  final List<Color> gradient;
  final double strokeWidth;
  final Animation<double> animation;

  _ArcMeterPainter({
    required this.progress,
    required this.gradient,
    required this.strokeWidth,
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.38;
    final startAngle = pi * 0.75;
    final totalSweep = pi * 1.5;
    final t = Curves.easeOutCubic.transform(animation.value);
    final sweep = totalSweep * progress.clamp(0.0, 1.0) * t;

    final backgroundPaint =
        Paint()
          ..color = Colors.black.withValues(alpha:0.08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    final foregroundPaint =
        Paint()
          ..shader = SweepGradient(
            startAngle: startAngle,
            endAngle: startAngle + totalSweep,
            colors: gradient,
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweep,
      false,
      backgroundPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcMeterPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.gradient != gradient ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
