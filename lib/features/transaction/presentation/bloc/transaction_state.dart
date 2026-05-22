import 'package:equatable/equatable.dart';

import '../../domain/entities/transaction.dart';

enum TransactionStatus { initial, loading, success, failure }

class TransactionState extends Equatable {
  final TransactionStatus status;
  final List<TransactionEntity> transactions;
  final String? errorMessage;

  const TransactionState({
    required this.status,
    required this.transactions,
    this.errorMessage,
  });

  factory TransactionState.initial() {
    return const TransactionState(
      status: TransactionStatus.initial,
      transactions: [],
    );
  }

  TransactionState copyWith({
    TransactionStatus? status,
    List<TransactionEntity>? transactions,
    String? errorMessage,
  }) {
    return TransactionState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, transactions, errorMessage];
}
