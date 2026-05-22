import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendarc/features/dashboard/presentation/pages/widgets/consistency_bonus_section.dart';
import 'package:spendarc/features/dashboard/presentation/pages/widgets/dashboard_skeleton.dart';
import 'package:spendarc/features/dashboard/presentation/pages/widgets/insight_panel.dart';
import 'package:spendarc/features/dashboard/presentation/pages/widgets/recent_trasactions.dart';
import 'package:spendarc/features/dashboard/presentation/pages/widgets/topsummary_card.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../injection_container.dart';
import '../../../../shared/widgets/adaptive_layout.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../transaction/presentation/bloc/transaction_bloc.dart';
import '../../../transaction/presentation/bloc/transaction_event.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<DashboardBloc>()..add(const LoadSummary()),
        ),
        BlocProvider(
          create: (_) => sl<TransactionBloc>()..add(const LoadTransactions()),
        ),
      ],
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state.status == DashboardStatus.loading) {
            return DashboardSkeleton();
          }

          if (state.status == DashboardStatus.failure) {
            return ErrorState(
              message: state.errorMessage ?? 'Unable to load summary.',
              onRetry:
                  () => context.read<DashboardBloc>().add(const LoadSummary()),
            );
          }

          final summary = state.summary;
          if (summary == null) {
            return const EmptyState(
              title: 'No insights yet',
              subtitle: 'Add your first transaction to unlock analytics.',
            );
          }

          final content = SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TopSummaryCard(summary: summary),
                const SizedBox(height: AppSpacing.lg),
                ConsistencyBonusSection(),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Recent transactions'),
                const SizedBox(height: AppSpacing.md),
                RecentTransactions(),
              ],
            ),
          );

          return AdaptiveLayout(
            mobile: content,
            tablet: Row(
              children: [
                Expanded(child: content),
                const Expanded(child: InsightPanel()),
              ],
            ),
          );
        },
      ),
    );
  }
}

