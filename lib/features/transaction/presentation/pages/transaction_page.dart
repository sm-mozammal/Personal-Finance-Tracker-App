import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../injection_container.dart';
import '../../../../shared/animations/particle_burst.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../domain/entities/transaction.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';
import '../widgets/transaction_list.dart';

class TransactionPage extends StatelessWidget {
  const TransactionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TransactionBloc>()..add(const LoadTransactions()),
      child: const _TransactionView(),
    );
  }
}

class _TransactionView extends StatelessWidget {
  const _TransactionView();

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormatter();

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context, formatter),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<TransactionBloc, TransactionState>(
        listener: (context, state) {
          if (state.status == TransactionStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.status == TransactionStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TransactionList(
            transactions: state.transactions,
            onDelete:
                (id) => context.read<TransactionBloc>().add(
                  DeleteTransactionEvent(id),
                ),
          );
        },
      ),
    );
  }

  Future<void> _showAddSheet(
    BuildContext context,
    DateFormatter formatter,
  ) async {
    final bloc = context.read<TransactionBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    var selectedType = TransactionType.expense;
    const categories = [
      'General', 'Food', 'Transport', 'Shopping',
      'Entertainment', 'Health', 'Education', 'Bills', 'Other',
    ];
    var selectedCategory = 'General';

    InputDecoration inputDecoration(String label) {
      return InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.textSecondary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: AppColors.textSecondary.withValues(alpha:0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      );
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
                left: AppSpacing.md,
                right: AppSpacing.md,
                top: AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Add Transaction',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<TransactionType>(
                    segments: const [
                      ButtonSegment(
                        value: TransactionType.expense,
                        label: Text('Expense'),
                        icon: Icon(Icons.trending_down),
                      ),
                      ButtonSegment(
                        value: TransactionType.income,
                        label: Text('Income'),
                        icon: Icon(Icons.trending_up),
                      ),
                    ],
                    selected: {selectedType},
                    onSelectionChanged: (selection) {
                      setState(() => selectedType = selection.first);
                    },
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith(
                        (states) =>
                            states.contains(WidgetState.selected)
                                ? AppColors.primary.withValues(alpha:0.12)
                                : AppColors.surface,
                      ),
                      side: WidgetStateProperty.all(
                        BorderSide(
                          color: AppColors.textSecondary.withValues(alpha:0.3),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: titleController,
                    decoration: inputDecoration('Title'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: amountController,
                    decoration: inputDecoration('Amount'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: inputDecoration('Category'),
                    dropdownColor: AppColors.surface,
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      setState(() => selectedCategory = val ?? 'General');
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AnimatedButton(
                    label: 'Save transaction',
                    icon: Icons.check_circle_outline,
                    isFullWidth: true,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      final amount =
                          double.tryParse(amountController.text.trim()) ?? 0;
                      final transaction = TransactionEntity(
                        id: const Uuid().v4(),
                        title:
                            titleController.text.trim().isEmpty
                                ? 'Untitled'
                                : titleController.text.trim(),
                        amount: amount,
                        category: selectedCategory,
                        type: selectedType,
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                        isSynced: false,
                      );
                      bloc.add(AddTransactionEvent(transaction));
                      navigator.pop();
                      _showBurst(context);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            'Saved ${transaction.title} - ${formatter.short(transaction.createdAt)}',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showBurst(BuildContext context) {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (_) {
        return Positioned.fill(
          child: IgnorePointer(
            child: Center(child: ParticleBurst(color: AppColors.accent)),
          ),
        );
      },
    );

    overlay.insert(entry);
    Future<void>.delayed(const Duration(milliseconds: 700), entry.remove);
  }
}
