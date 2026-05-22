import 'package:equatable/equatable.dart';

class CategoryBreakdown extends Equatable {
  final String category;
  final double total;

  const CategoryBreakdown({required this.category, required this.total});

  @override
  List<Object?> get props => [category, total];
}
