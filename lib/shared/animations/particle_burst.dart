import 'dart:math';

import 'package:flutter/material.dart';

class ParticleBurst extends StatefulWidget {
  final Color color;
  final int count;
  final double size;

  const ParticleBurst({
    super.key,
    required this.color,
    this.count = 24,
    this.size = 120,
  });

  @override
  State<ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<ParticleBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    final rand = Random(7);
    _particles = List.generate(widget.count, (_) {
      final angle = rand.nextDouble() * pi * 2;
      return _Particle(
        angle: angle,
        speed: 0.35 + rand.nextDouble() * 0.5,
        radius: 2 + rand.nextDouble() * 2.5,
        delay: rand.nextDouble() * 0.2,
      );
    });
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
        painter: _ParticleBurstPainter(
          progress: _controller,
          color: widget.color,
          particles: _particles,
        ),
        child: SizedBox(height: widget.size, width: widget.size),
      ),
    );
  }
}

class _Particle {
  final double angle;
  final double speed;
  final double radius;
  final double delay;

  const _Particle({
    required this.angle,
    required this.speed,
    required this.radius,
    required this.delay,
  });
}

class _ParticleBurstPainter extends CustomPainter {
  final Animation<double> progress;
  final Color color;
  final List<_Particle> particles;

  _ParticleBurstPainter({
    required this.progress,
    required this.color,
    required this.particles,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final t = Curves.easeOutCubic.transform(progress.value);

    for (final particle in particles) {
      final localT = ((t - particle.delay) / (1 - particle.delay)).clamp(
        0.0,
        1.0,
      );
      final distance = size.width * particle.speed * localT;
      final dx = cos(particle.angle) * distance;
      final dy = sin(particle.angle) * distance;
      final fade = (1 - localT).clamp(0.0, 1.0);
      final paint = Paint()..color = color.withValues(alpha:fade);
      canvas.drawCircle(center + Offset(dx, dy), particle.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleBurstPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.particles != particles;
  }
}
