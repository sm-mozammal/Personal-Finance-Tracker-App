import 'package:equatable/equatable.dart';

class TrendPoint extends Equatable {
  final DateTime date;
  final double value;

  const TrendPoint({required this.date, required this.value});

  @override
  List<Object?> get props => [date, value];
}
