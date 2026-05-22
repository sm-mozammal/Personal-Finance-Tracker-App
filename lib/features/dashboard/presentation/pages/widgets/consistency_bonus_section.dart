
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendarc/config/theme/app_theme.dart';
import 'package:spendarc/features/transaction/domain/entities/transaction.dart';
import 'package:spendarc/features/transaction/presentation/bloc/transaction_bloc.dart';
import 'package:spendarc/features/transaction/presentation/bloc/transaction_state.dart';
import 'package:spendarc/shared/animations/particle_burst.dart';
import 'package:spendarc/shared/animations/progress_ring.dart';
import 'package:spendarc/shared/widgets/app_card.dart';


class ConsistencyBonusSection extends StatelessWidget {
  const ConsistencyBonusSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        final streak = _calculateStreak(state.transactions);
        final progress = (streak / 7).clamp(0.0, 1.0);

        return AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Consistency bonus',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Keep logging daily to unlock rewards.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          '$streak day streak',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  ProgressRing(progress: progress, color: AppColors.accent),
                  ParticleBurst(color: AppColors.accent),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  int _calculateStreak(List<TransactionEntity> transactions) {
    if (transactions.isEmpty) return 0;
    final dates =
        transactions
            .map(
              (item) => DateTime(
                item.createdAt.year,
                item.createdAt.month,
                item.createdAt.day,
              ),
            )
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    var streak = 0;
    var cursor = DateTime.now();
    for (final date in dates) {
      final normalized = DateTime(date.year, date.month, date.day);
      final cursorDay = DateTime(cursor.year, cursor.month, cursor.day);
      if (normalized == cursorDay) {
        streak += 1;
        cursor = cursorDay.subtract(const Duration(days: 1));
      } else if (normalized.isBefore(cursorDay)) {
        break;
      }
    }
    return streak;
  }
}

