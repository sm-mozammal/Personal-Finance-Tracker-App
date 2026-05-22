import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendarc/config/theme/app_theme.dart';
import 'package:spendarc/features/transaction/presentation/bloc/transaction_bloc.dart';
import 'package:spendarc/features/transaction/presentation/bloc/transaction_event.dart';
import 'package:spendarc/features/transaction/presentation/bloc/transaction_state.dart';
import 'package:spendarc/features/transaction/presentation/widgets/transaction_tile.dart';
import 'package:spendarc/shared/widgets/empty_state.dart';
import 'package:spendarc/shared/widgets/error_state.dart';
import 'package:spendarc/shared/widgets/skeleton.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        if (state.status == TransactionStatus.loading) {
          return Column(
            children: const [
              Skeleton(height: 74, width: double.infinity),
              SizedBox(height: AppSpacing.md),
              Skeleton(height: 74, width: double.infinity),
            ],
          );
        }

        if (state.status == TransactionStatus.failure) {
          return ErrorState(
            message: state.errorMessage ?? 'Unable to load transactions.',
            onRetry:
                () => context.read<TransactionBloc>().add(
                  const LoadTransactions(),
                ),
          );
        }

        if (state.transactions.isEmpty) {
          return const EmptyState(
            title: 'No transactions',
            subtitle: 'Add your first expense to see it here.',
          );
        }

        final items = state.transactions.take(5).toList();
        return ListView.builder(
          itemBuilder: (context, index) {
            return Padding(
              padding:  EdgeInsets.symmetric(vertical:  5.0),
              child: TransactionTile(transaction: items[index]),
            );
          },
          itemCount: items.length,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
        );
      },
    );
  }
}

