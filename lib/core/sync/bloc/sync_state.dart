import 'package:equatable/equatable.dart';

enum SyncStatus { initial, inProgress, success, failure }

class SyncState extends Equatable {
  final SyncStatus status;
  final bool isOnline;
  final String? message;
  final String? errorMessage;
  final int syncedCount;

  const SyncState({
    required this.status,
    required this.isOnline,
    required this.syncedCount,
    this.message,
    this.errorMessage,
  });

  factory SyncState.initial() {
    return const SyncState(
      status: SyncStatus.initial,
      isOnline: true,
      syncedCount: 0,
    );
  }

  SyncState copyWith({
    SyncStatus? status,
    bool? isOnline,
    String? message,
    String? errorMessage,
    int? syncedCount,
  }) {
    return SyncState(
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
      message: message,
      errorMessage: errorMessage,
      syncedCount: syncedCount ?? this.syncedCount,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isOnline,
    message,
    errorMessage,
    syncedCount,
  ];
}
