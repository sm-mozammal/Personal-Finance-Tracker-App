import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class LoadSummary extends DashboardEvent {
  const LoadSummary();
}

class SummaryRefreshRequested extends DashboardEvent {
  const SummaryRefreshRequested();
}
