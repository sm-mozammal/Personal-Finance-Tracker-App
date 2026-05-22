// ── Skeleton withValues(alpha:withValues(alpha:withValues(alpha:
import 'package:flutter/material.dart';
import 'package:spendarc/config/theme/app_theme.dart';
import 'package:spendarc/shared/widgets/skeleton.dart' show Skeleton;

class AnalyticsSkeleton extends StatelessWidget {
  const AnalyticsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: const [
        Skeleton(height: 260, width: double.infinity),
        SizedBox(height: AppSpacing.lg),
        Skeleton(height: 220, width: double.infinity),
      ],
    );
  }
}