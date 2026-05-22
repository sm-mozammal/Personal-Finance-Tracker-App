import 'package:flutter/material.dart';
import 'package:spendarc/config/theme/app_theme.dart';
import 'package:spendarc/shared/widgets/skeleton.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: const [
        Skeleton(height: 180, width: double.infinity),
        SizedBox(height: AppSpacing.lg),
        Skeleton(height: 120, width: double.infinity),
        SizedBox(height: AppSpacing.lg),
        Skeleton(height: 74, width: double.infinity),
        SizedBox(height: AppSpacing.md),
        Skeleton(height: 74, width: double.infinity),
      ],
    );
  }
}