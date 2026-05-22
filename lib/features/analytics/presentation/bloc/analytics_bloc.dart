import 'dart:async';


import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/streams/app_event_bus.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_category_breakdown.dart';
import '../../domain/usecases/get_trend.dart';
import 'analytics_event.dart';
import 'analytics_state.dart';

class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  final GetTrend getTrend;
  final GetCategoryBreakdown getCategoryBreakdown;
  final AppEventBus eventBus;
  StreamSubscription<AppEvent>? _busSubscription;

  AnalyticsBloc({
    required this.getTrend,
    required this.getCategoryBreakdown,
    required this.eventBus,
  }) : super(AnalyticsState.initial()) {
    on<LoadAnalytics>(_onLoad);
    on<AnalyticsRefreshRequested>(_onRefresh);

    _busSubscription = eventBus.stream.listen((event) {
      if (event is TransactionsChanged) {
        add(const AnalyticsRefreshRequested());
      }
    });
  }

  Future<void> _onLoad(
    LoadAnalytics event,
    Emitter<AnalyticsState> emit,
  ) async {
    emit(state.copyWith(status: AnalyticsStatus.loading));
    final trendResult = await getTrend(const NoParams());
    final breakdownResult = await getCategoryBreakdown(const NoParams());

    trendResult.fold(
      (failure) => emit(
        state.copyWith(
          status: AnalyticsStatus.failure,
          errorMessage: failure.userMessage,
        ),
      ),
      (trend) {
        breakdownResult.fold(
          (failure) => emit(
            state.copyWith(
              status: AnalyticsStatus.failure,
              errorMessage: failure.userMessage,
            ),
          ),
          (categories) => emit(
            state.copyWith(
              status: AnalyticsStatus.success,
              trend: trend,
              categories: categories,
              errorMessage: null,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onRefresh(
    AnalyticsRefreshRequested event,
    Emitter<AnalyticsState> emit,
  ) async {
    final trendResult = await getTrend(const NoParams());
    final breakdownResult = await getCategoryBreakdown(const NoParams());

    trendResult.fold(
      (failure) => emit(
        state.copyWith(
          status: AnalyticsStatus.failure,
          errorMessage: failure.userMessage,
        ),
      ),
      (trend) {
        breakdownResult.fold(
          (failure) => emit(
            state.copyWith(
              status: AnalyticsStatus.failure,
              errorMessage: failure.userMessage,
            ),
          ),
          (categories) => emit(
            state.copyWith(
              status: AnalyticsStatus.success,
              trend: trend,
              categories: categories,
              errorMessage: null,
            ),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _busSubscription?.cancel();
    return super.close();
  }
}
