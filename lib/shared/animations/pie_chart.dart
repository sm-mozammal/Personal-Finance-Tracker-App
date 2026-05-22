import 'dart:math';
import 'package:flutter/material.dart';

class PieSlice {
  final String label;
  final double value;
  final Color color;

  const PieSlice({
    required this.label,
    required this.value,
    required this.color,
  });
}

class PieChart extends StatefulWidget {
  final List<PieSlice> slices;
  final ValueChanged<int>? onSliceSelected;

  const PieChart({super.key, required this.slices, this.onSliceSelected});

  @override
  State<PieChart> createState() => _PieChartState();
}

class _PieChartState extends State<PieChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int? _selectedIndex;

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

  void _onTapDown(TapDownDetails details, Size size) {
    final center = size.center(Offset.zero);
    final local = details.localPosition;
    final dx = local.dx - center.dx;
    final dy = local.dy - center.dy;
    final distance = sqrt(dx * dx + dy * dy);
    final radius = size.width * 0.4;

    if (distance > radius) return;

    var angle = atan2(dy, dx) + pi / 2;
    if (angle < 0) angle += pi * 2;

    final total = widget.slices.fold<double>(0, (sum, s) => sum + s.value);
    var current = 0.0;
    for (var i = 0; i < widget.slices.length; i++) {
      final sweep = (widget.slices[i].value / total) * (pi * 2);
      if (angle >= current && angle <= current + sweep) {
        setState(() => _selectedIndex = i);
        widget.onSliceSelected?.call(i);
        return;
      }
      current += sweep;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxWidth);
        return GestureDetector(
          onTapDown: (details) => _onTapDown(details, size),
          child: RepaintBoundary(
            child: CustomPaint(
              size: size,
              painter: _PieChartPainter(
                slices: widget.slices,
                selectedIndex: _selectedIndex,
                animation: _controller,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final List<PieSlice> slices;
  final int? selectedIndex;
  final Animation<double> animation;

  _PieChartPainter({
    required this.slices,
    required this.selectedIndex,
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (slices.isEmpty) return;

    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) return;
    final center = size.center(Offset.zero);
    final radius = size.width * 0.4;
    final t = Curves.easeOutCubic.transform(animation.value);

    var startAngle = -pi / 2;
    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final sweep = (slice.value / total) * (pi * 2) * t;
      final isSelected = i == selectedIndex;
      final explode = isSelected ? 10.0 : 0.0;
      final dx = cos(startAngle + sweep / 2) * explode;
      final dy = sin(startAngle + sweep / 2) * explode;

      final paint =
          Paint()
            ..style = PaintingStyle.fill
            ..color = slice.color;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        true,
        paint,
      );
      canvas.restore();

      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
