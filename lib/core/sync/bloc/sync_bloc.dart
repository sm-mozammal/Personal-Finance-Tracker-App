import 'dart:async';


import 'package:flutter_bloc/flutter_bloc.dart';

import '../../error/failures.dart';
import '../../platform/network_info.dart';
import '../sync_service.dart';
import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final SyncService syncService;
  final NetworkInfo networkInfo;
  StreamSubscription<bool>? _subscription;

  SyncBloc({required this.syncService, required this.networkInfo})
    : super(SyncState.initial()) {
    on<SyncInitialized>(_onInitialized);
    on<SyncRequested>(_onRequested);
    on<SyncConnectivityChanged>(_onConnectivityChanged);

    _subscription = networkInfo.onStatusChange.listen(
      (isOnline) => add(SyncConnectivityChanged(isOnline)),
    );
  }

  Future<void> _onInitialized(
    SyncInitialized event,
    Emitter<SyncState> emit,
  ) async {
    final isOnline = await networkInfo.isConnected;
    add(SyncConnectivityChanged(isOnline));
    if (isOnline) {
      add(const SyncRequested());
    }
  }

  Future<void> _onConnectivityChanged(
    SyncConnectivityChanged event,
    Emitter<SyncState> emit,
  ) async {
    emit(
      state.copyWith(
        isOnline: event.isOnline,
        status: event.isOnline ? state.status : SyncStatus.initial,
        message: null,
        errorMessage: null,
      ),
    );

    if (event.isOnline) {
      add(const SyncRequested());
    }
  }

  Future<void> _onRequested(
    SyncRequested event,
    Emitter<SyncState> emit,
  ) async {
    if (!state.isOnline || state.status == SyncStatus.inProgress) {
      return;
    }

    emit(
      state.copyWith(
        status: SyncStatus.inProgress,
        message: null,
        errorMessage: null,
      ),
    );

    try {
      final report = await syncService.syncPending();
      final message =
          report.syncedCount > 0 ? 'Data synced with server ✅' : null;
      emit(
        state.copyWith(
          status: SyncStatus.success,
          syncedCount: report.syncedCount,
          message: message,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: SyncStatus.failure,
          errorMessage: failure.userMessage,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
