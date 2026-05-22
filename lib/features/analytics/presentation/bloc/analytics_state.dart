import 'package:equatable/equatable.dart';

import '../../domain/entities/category_breakdown.dart';
import '../../domain/entities/trend.dart';

enum AnalyticsStatus { initial, loading, success, failure }

class AnalyticsState extends Equatable {
  final AnalyticsStatus status;
  final List<TrendPoint> trend;
  final List<CategoryBreakdown> categories;
  final String? errorMessage;

  const AnalyticsState({
    required this.status,
    required this.trend,
    required this.categories,
    this.errorMessage,
  });

  factory AnalyticsState.initial() {
    return const AnalyticsState(
      status: AnalyticsStatus.initial,
      trend: [],
      categories: [],
    );
  }

  AnalyticsState copyWith({
    AnalyticsStatus? status,
    List<TrendPoint>? trend,
    List<CategoryBreakdown>? categories,
    String? errorMessage,
  }) {
    return AnalyticsState(
      status: status ?? this.status,
      trend: trend ?? this.trend,
      categories: categories ?? this.categories,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, trend, categories, errorMessage];
}
