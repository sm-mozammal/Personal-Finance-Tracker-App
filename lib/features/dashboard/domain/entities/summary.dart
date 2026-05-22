import 'package:equatable/equatable.dart';

class Summary extends Equatable {
  final double totalSpent;
  final double totalIncome;
  final double totalExpense;
  final int totalTransactions;
  final String topCategory;

  const Summary({
    required this.totalSpent,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalTransactions,
    required this.topCategory,
  });

  @override
  List<Object?> get props => [
    totalSpent,
    totalIncome,
    totalExpense,
    totalTransactions,
    topCategory,
  ];
}
