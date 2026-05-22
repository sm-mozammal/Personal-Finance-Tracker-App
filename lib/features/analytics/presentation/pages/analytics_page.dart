
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendarc/core/constants/app_constants.dart';
import 'package:spendarc/features/analytics/presentation/pages/widgets/analytics_skeleton.dart';
import 'package:spendarc/features/analytics/presentation/pages/widgets/legend.dart';
import 'package:spendarc/shared/animations/line_chart.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../injection_container.dart';
import '../../../../shared/animations/pie_chart.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../domain/entities/category_breakdown.dart';
import '../bloc/analytics_bloc.dart';
import '../bloc/analytics_event.dart';
import '../bloc/analytics_state.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AnalyticsBloc>()..add(const LoadAnalytics()),
      child: const _AnalyticsView(),
    );
  }
}

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  // ── Month abbreviations withValues(alpha:withValues(alpha:────


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: BlocBuilder<AnalyticsBloc, AnalyticsState>(
        builder: (context, state) {
          if (state.status == AnalyticsStatus.loading) {
            return const AnalyticsSkeleton();
          }

          if (state.status == AnalyticsStatus.failure) {
            return ErrorState(
              message: state.errorMessage ?? 'Unable to load analytics.',
              onRetry: () =>
                  context.read<AnalyticsBloc>().add(const LoadAnalytics()),
            );
          }

          if (state.trend.isEmpty && state.categories.isEmpty) {
            return const EmptyState(
              title: 'No insights yet',
              subtitle: 'Add transactions to unlock analytics.',
            );
          }

          final values = state.trend.map((p) => p.value).toList();
          final slices = _mapSlices(state.categories);

          // ── Build two-line date labels: "29 May\nWed" withValues(alpha:
          final now = DateTime.now();
          final dateLabels = List.generate(7, (i) {
            final day = now.subtract(Duration(days: 6 - i));
            final isToday = i == 6;
            if (isToday) return 'Today\n';
            final mon = AppConstants.months[day.month - 1];
            final dow = AppConstants.days[(day.weekday - 1) % 7];
            return '${day.day} $mon\n$dow';
          });

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              // ── Pie chart withValues(alpha:withValues(alpha:
              const SectionHeader(title: 'Spending distribution'),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  children: [
                    SizedBox(height: 220, child: PieChart(slices: slices)),
                    const SizedBox(height: AppSpacing.lg),
                     Legend(slices: slices),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Line chart withValues(alpha:withValues(alpha:────
              const SectionHeader(title: 'Weekly spend trend'),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Animated custom-paint line chart ──
                    AnimatedLineChart(
                      values: values,
                      labels: dateLabels,
                      lineColor: AppColors.secondary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (values.isNotEmpty)
                      Text(
                        'Latest: ৳ ${values.last.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Slices withValues(alpha:withValues(alpha:withValues(alpha:──
List<PieSlice> _mapSlices(List<CategoryBreakdown> categories) {
  final palette = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.accent,
    AppColors.success,
    Colors.purple,
    Colors.indigo,
    Colors.purpleAccent,
    Colors.redAccent,
  ];

  if (categories.isEmpty) {
    return [
      const PieSlice(label: 'General', value: 1, color: AppColors.primary),
    ];
  }

  return List.generate(categories.length, (i) {
    final item = categories[i];
    return PieSlice(
      label: item.category,
      value: item.total < 0 ? item.total.abs() : item.total,
      color: palette[i % palette.length],
    );
  });
}

