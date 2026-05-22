import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/streams/app_event_bus.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/add_transaction.dart';
import '../../domain/usecases/delete_transaction.dart';
import '../../domain/usecases/get_transactions.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final GetTransactions getTransactions;
  final AddTransaction addTransaction;
  final DeleteTransaction deleteTransaction;
  final AppEventBus eventBus;
  StreamSubscription<AppEvent>? _busSubscription;

  TransactionBloc({
    required this.getTransactions,
    required this.addTransaction,
    required this.deleteTransaction,
    required this.eventBus,
  }) : super(TransactionState.initial()) {
    on<LoadTransactions>(_onLoad);
    on<AddTransactionEvent>(_onAdd);
    on<DeleteTransactionEvent>(_onDelete);
    on<TransactionsRefreshRequested>(_onRefresh);

    _busSubscription = eventBus.stream.listen((event) {
      if (event is TransactionsChanged) {
        add(const TransactionsRefreshRequested());
      }
    });
  }

  Future<void> _onLoad(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));
    final result = await getTransactions(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: failure.userMessage,
        ),
      ),
      (transactions) => emit(
        state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
          errorMessage: null,
        ),
      ),
    );
  }

  Future<void> _onRefresh(
    TransactionsRefreshRequested event,
    Emitter<TransactionState> emit,
  ) async {
    final result = await getTransactions(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TransactionStatus.failure,
          errorMessage: failure.userMessage,
        ),
      ),
      (transactions) => emit(
        state.copyWith(
          status: TransactionStatus.success,
          transactions: transactions,
          errorMessage: null,
        ),
      ),
    );
  }

  Future<void> _onAdd(
    AddTransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    final previous = List<TransactionEntity>.from(state.transactions);
    final updated = List<TransactionEntity>.from(state.transactions)
      ..insert(0, event.transaction);

    emit(
      state.copyWith(
        status: TransactionStatus.success,
        transactions: updated,
        errorMessage: null,
      ),
    );

    final result = await addTransaction(event.transaction);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TransactionStatus.failure,
          transactions: previous,
          errorMessage: failure.userMessage,
        ),
      ),
      (_) => emit(state.copyWith(status: TransactionStatus.success)),
    );
  }

  Future<void> _onDelete(
    DeleteTransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    final previous = List<TransactionEntity>.from(state.transactions);
    final updated = previous.where((item) => item.id != event.id).toList();

    emit(
      state.copyWith(
        status: TransactionStatus.success,
        transactions: updated,
        errorMessage: null,
      ),
    );

    final result = await deleteTransaction(event.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TransactionStatus.failure,
          transactions: previous,
          errorMessage: failure.userMessage,
        ),
      ),
      (_) => emit(state.copyWith(status: TransactionStatus.success)),
    );
  }

  @override
  Future<void> close() async {
    await _busSubscription?.cancel();
    return super.close();
  }
}
