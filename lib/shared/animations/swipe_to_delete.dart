import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class SwipeToDelete extends StatefulWidget {
  final Widget child;
  final VoidCallback onDismissed;
  final double dismissThreshold;
  final Future<bool> Function()? confirmDismiss;

  const SwipeToDelete({
    super.key,
    required this.child,
    required this.onDismissed,
    this.dismissThreshold = 0.55,
    this.confirmDismiss,
  });

  @override
  State<SwipeToDelete> createState() => _SwipeToDeleteState();
}

class _SwipeToDeleteState extends State<SwipeToDelete>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _dragOffset = 0;
  double _maxDrag = 240;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this)..value = 0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    if (delta > 0 && _dragOffset >= 0) {
      return;
    }
    _dragOffset = (_dragOffset + delta).clamp(-_maxDrag, 0);
    _controller.value = _dragOffset;
  }

  Future<void> _handleDragEnd(DragEndDetails details) async {
    final velocity = details.primaryVelocity ?? 0;
    final progress = _dragOffset.abs() / _maxDrag;
    final shouldDismiss = progress > widget.dismissThreshold || velocity < -900;

    if (shouldDismiss) {
      final confirmed = await widget.confirmDismiss?.call() ?? true;
      if (!confirmed) {
        await _runSpring(to: 0, velocity: velocity / 1000);
        _dragOffset = 0;
        return;
      }

      _runSpring(
        to: -_maxDrag * 1.1,
        velocity: velocity / 1000,
      ).whenComplete(widget.onDismissed);
    } else {
      await _runSpring(to: 0, velocity: velocity / 1000);
      _dragOffset = 0;
    }
  }

  Future<void> _runSpring({required double to, required double velocity}) {
    final simulation = SpringSimulation(
      const SpringDescription(mass: 1, stiffness: 300, damping: 26),
      _controller.value,
      to,
      velocity,
    );
    return _controller.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _maxDrag = constraints.maxWidth * 0.65;

        return GestureDetector(
          onHorizontalDragUpdate: _handleDragUpdate,
          onHorizontalDragEnd: _handleDragEnd,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Positioned.fill(
                child: Container(
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(_controller.value, 0),
                    child: child,
                  );
                },
                child: widget.child,
              ),
            ],
          ),
        );
      },
    );
  }
}
