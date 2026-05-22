
import 'package:flutter/material.dart';
import 'package:spendarc/config/theme/app_theme.dart';
import 'package:spendarc/features/dashboard/domain/entities/summary.dart';
import 'package:spendarc/features/dashboard/presentation/pages/widgets/metric_pill.dart';
import 'package:spendarc/shared/animations/arc_meter.dart';
import 'package:spendarc/shared/widgets/animated_counter.dart';
import 'package:spendarc/shared/widgets/app_card.dart';

class TopSummaryCard extends StatelessWidget {
  final Summary summary;

  const TopSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final income = summary.totalIncome;
    final expense = summary.totalExpense;
    final ratio = income <= 0 ? 0.0 : (expense / income).clamp(0.0, 1.0);
    final ratioLabel = '${(ratio * 100).round()}%';

    return AppCard(
      color: AppColors.primary,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total balance',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: AppSpacing.sm),
          AnimatedCounter(
            value: summary.totalSpent,
            prefix: '৳ ',
            style: Theme.of(
              context,
            ).textTheme.headlineLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    MetricPill(
                      label: 'Income',
                      value: income,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MetricPill(
                      label: 'Expense',
                      value: expense,
                      color: AppColors.accent,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              ArcMeter(
                progress: ratio,
                gradient: [AppColors.accent, AppColors.secondary],
                size: 120,
                strokeWidth: 12,
                label: 'Expense vs Income',
                valueText: ratioLabel,
                textColor: Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
