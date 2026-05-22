
// ── Legend withValues(alpha:withValues(alpha:withValues(alpha:──
import 'package:flutter/material.dart';
import 'package:spendarc/shared/animations/pie_chart.dart';

class Legend extends StatelessWidget {
  final List<PieSlice> slices;
  const Legend({super.key, required this.slices});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final slice in slices)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 10,
                width: 10,
                decoration: BoxDecoration(
                  color: slice.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                slice.label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
      ],
    );
  }
}
