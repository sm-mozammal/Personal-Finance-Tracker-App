import 'package:equatable/equatable.dart';

import '../../domain/entities/summary.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardState extends Equatable {
  final DashboardStatus status;
  final Summary? summary;
  final String? errorMessage;

  const DashboardState({required this.status, this.summary, this.errorMessage});

  factory DashboardState.initial() {
    return const DashboardState(status: DashboardStatus.initial);
  }

  DashboardState copyWith({
    DashboardStatus? status,
    Summary? summary,
    String? errorMessage,
  }) {
    return DashboardState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, summary, errorMessage];
}
