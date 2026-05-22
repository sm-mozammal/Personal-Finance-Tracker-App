import 'dart:async';


import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/streams/app_event_bus.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_summary.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetSummary getSummary;
  final AppEventBus eventBus;
  StreamSubscription<AppEvent>? _busSubscription;

  DashboardBloc({required this.getSummary, required this.eventBus})
    : super(DashboardState.initial()) {
    on<LoadSummary>(_onLoad);
    on<SummaryRefreshRequested>(_onRefresh);

    _busSubscription = eventBus.stream.listen((event) {
      if (event is TransactionsChanged) {
        add(const SummaryRefreshRequested());
      }
    });
  }

  Future<void> _onLoad(LoadSummary event, Emitter<DashboardState> emit) async {
    emit(state.copyWith(status: DashboardStatus.loading));
    final result = await getSummary(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DashboardStatus.failure,
          errorMessage: failure.userMessage,
        ),
      ),
      (summary) => emit(
        state.copyWith(
          status: DashboardStatus.success,
          summary: summary,
          errorMessage: null,
        ),
      ),
    );
  }

  Future<void> _onRefresh(
    SummaryRefreshRequested event,
    Emitter<DashboardState> emit,
  ) async {
    final result = await getSummary(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DashboardStatus.failure,
          errorMessage: failure.userMessage,
        ),
      ),
      (summary) => emit(
        state.copyWith(
          status: DashboardStatus.success,
          summary: summary,
          errorMessage: null,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _busSubscription?.cancel();
    return super.close();
  }
}
