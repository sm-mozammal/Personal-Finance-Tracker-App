import 'package:flutter/material.dart';

import '../../../../shared/animations/swipe_to_delete.dart';
import '../../domain/entities/transaction.dart';
import 'transaction_tile.dart';

class TransactionList extends StatelessWidget {
  final List<TransactionEntity> transactions;
  final ValueChanged<String> onDelete;

  const TransactionList({
    super.key,
    required this.transactions,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Center(child: Text('No transactions yet.'));
    }

    return ListView.separated(
      
      padding: const EdgeInsets.all(16),
      itemCount: transactions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = transactions[index];
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 300 + (index * 40)),
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 12 * (1 - value)),
              child: Opacity(opacity: value, child: child),
            );
          },
          child: SwipeToDelete(
            confirmDismiss: () async {
              final result = await showDialog<bool>(
                context: context,
                builder: (dialogContext) {
                  return AlertDialog(
                    title: const Text('Delete transaction?'),
                    content: Text(
                      'This will permanently remove "${item.title}".',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        child: const Text('Delete'),
                      ),
                    ],
                  );
                },
              );
              return result ?? false;
            },
            onDismissed: () => onDelete(item.id),
            child: TransactionTile(transaction: item),
          ),
        );
      },
    );
  }
}
