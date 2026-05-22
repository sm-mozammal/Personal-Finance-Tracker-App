import 'dart:math' as math;
import 'package:flutter/material.dart';


class AnimatedLineChart extends StatefulWidget {
  final List<double> values;

  /// Two-line labels: e.g. "29 May\nWed"
  final List<String> labels;
  final Color lineColor;
  final Duration animationDuration;

  const AnimatedLineChart({
    super.key,
    required this.values,
    required this.labels,
    this.lineColor = const Color(0xFF2563EB),
    this.animationDuration = const Duration(milliseconds: 1400),
  });

  @override
  State<AnimatedLineChart> createState() => _AnimatedLineChartState();
}

class _AnimatedLineChartState extends State<AnimatedLineChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _drawProgress;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _drawProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.85, curve: Curves.easeInOutCubic),
    );

    _fadeIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values != widget.values) {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _LineChartPainter(
            values: widget.values,
            labels: widget.labels,
            lineColor: widget.lineColor,
            drawProgress: _drawProgress.value,
            dotFade: _fadeIn.value,
          ),
          size: const Size(double.infinity, 220),
        );
      },
    );
  }
}

//  Painter
class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final double drawProgress; // 0→1: how far the line has been drawn
  final double dotFade;      // 0→1: opacity of dots & labels

  static const _padL = 58.0;
  static const _padR = 16.0;
  static const _padT = 16.0;
  static const _padB = 52.0;
  static const _gridCount = 5;

  _LineChartPainter({
    required this.values,
    required this.labels,
    required this.lineColor,
    required this.drawProgress,
    required this.dotFade,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final chartW = size.width - _padL - _padR;
    final chartH = size.height - _padT - _padB;

    final maxVal = values.reduce(math.max);
    final minVal = 0.0;
    final range = (maxVal - minVal).clamp(1.0, double.infinity);

    // ── Grid & Y labels ─────
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha:0.18)
      ..strokeWidth = 1;

    for (int i = 0; i <= _gridCount; i++) {
      final y = _padT + (chartH / _gridCount) * i;
      _drawDashedLine(
        canvas,
        Offset(_padL, y),
        Offset(size.width - _padR, y),
        gridPaint,
      );
      final value = maxVal * (1 - i / _gridCount);
      _drawText(
        canvas,
        _formatValue(value),
        Offset(_padL - 6, y),
        fontSize: 10,
        color: Colors.grey.shade500,
        align: TextAlign.right,
        maxWidth: _padL - 8,
      );
    }

    // ── Compute canonical points ──
    final n = values.length;
    final pts = List.generate(n, (i) {
      final x = _padL + chartW / (n - 1) * i;
      final y = _padT + chartH * (1 - (values[i] - minVal) / range);
      return Offset(x, y);
    });

    // ── Interpolate the "live" draw path 
    final totalSegments = n - 1;
    final drawnSegments = drawProgress * totalSegments;
    final fullSegments = drawnSegments.floor();
    final partial = drawnSegments - fullSegments;

    // Build the path of points drawn so far
    final drawn = <Offset>[];
    for (int i = 0; i <= fullSegments && i < n; i++) {
      drawn.add(pts[i]);
    }
    // Add the partially drawn tip
    if (fullSegments < totalSegments && drawn.isNotEmpty) {
      final a = pts[fullSegments];
      final b = pts[math.min(fullSegments + 1, n - 1)];
      drawn.add(Offset.lerp(a, b, partial)!);
    }

    if (drawn.length < 2) return;

    // ── Gradient fill ─
    final fillPath = Path()
      ..moveTo(drawn.first.dx, _padT + chartH)
      ..lineTo(drawn.first.dx, drawn.first.dy);
    for (int i = 1; i < drawn.length; i++) {
      fillPath.lineTo(drawn[i].dx, drawn[i].dy);
    }
    fillPath
      ..lineTo(drawn.last.dx, _padT + chartH)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha:0.22),
            lineColor.withValues(alpha:0.0),
          ],
        ).createShader(
          Rect.fromLTWH(_padL, _padT, chartW, chartH),
        ),
    );

    // ── Line ────
    final linePath = Path()..moveTo(drawn.first.dx, drawn.first.dy);
    for (int i = 1; i < drawn.length; i++) {
      linePath.lineTo(drawn[i].dx, drawn[i].dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // ── Dots (fade in after line passes) 
    for (int i = 0; i < drawn.length; i++) {
      // Each dot fades in after the line has reached it
      final dotProgress = ((drawProgress * totalSegments) - i).clamp(0.0, 1.0);
      if (dotProgress <= 0) continue;
      final opacity = dotProgress * dotFade;
      _drawDot(canvas, drawn[i], lineColor, opacity);
    }

    // ── X labels ─────
    for (int i = 0; i < labels.length && i < n; i++) {
      final x = pts[i].dx;
      final yBase = _padT + chartH + 10;
      final parts = labels[i].split('\n');
      for (int j = 0; j < parts.length; j++) {
        _drawText(
          canvas,
          parts[j],
          Offset(x, yBase + j * 14),
          fontSize: 9.5,
          color: Colors.grey.shade500.withValues(alpha:dotFade),
          align: TextAlign.center,
          maxWidth: 60,
          centered: true,
        );
      }
    }
  }

  void _drawDot(Canvas canvas, Offset center, Color color, double opacity) {
    canvas.drawCircle(
      center,
      5.5,
      Paint()..color = Colors.white.withValues(alpha:opacity),
    );
    canvas.drawCircle(
      center,
      5.5,
      Paint()
        ..color = color.withValues(alpha:opacity * 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawCircle(
      center,
      3.5,
      Paint()..color = color.withValues(alpha:opacity),
    );
  }

  void _drawDashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dashLen = 4.0;
    const gapLen = 4.0;
    final dist = (b - a).distance;
    if (dist == 0) return;
    final dir = (b - a) / dist;
    double traveled = 0;
    bool drawing = true;
    while (traveled < dist) {
      final seg = drawing ? dashLen : gapLen;
      final end = (traveled + seg).clamp(0.0, dist);
      if (drawing) {
        canvas.drawLine(a + dir * traveled, a + dir * end, paint);
      }
      traveled = end;
      drawing = !drawing;
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset position, {
    required double fontSize,
    required Color color,
    TextAlign align = TextAlign.left,
    double maxWidth = 80,
    bool centered = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, color: color, height: 1.2),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout(maxWidth: maxWidth);

    final dx = centered ? position.dx - tp.width / 2 : position.dx - tp.width;
    tp.paint(canvas, Offset(dx, position.dy - tp.height / 2));
  }

  String _formatValue(double v) {
    if (v >= 1000) return '৳${(v / 1000).toStringAsFixed(1)}k';
    return '৳${v.toStringAsFixed(0)}';
  }

  @override
  bool shouldRepaint(_LineChartPainter old) =>
      old.drawProgress != drawProgress ||
      old.dotFade != dotFade ||
      old.values != values ||
      old.lineColor != lineColor;
}

