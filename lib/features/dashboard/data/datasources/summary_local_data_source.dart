import 'package:hive/hive.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/summary.dart';

abstract class SummaryLocalDataSource {
  Future<Summary> getSummary();
}

class SummaryLocalDataSourceImpl implements SummaryLocalDataSource {
  final Box<Map> transactionBox;

  SummaryLocalDataSourceImpl(this.transactionBox);

  @override
  Future<Summary> getSummary() async {
    try {
      final values =
          transactionBox.values
              .map((value) => Map<String, dynamic>.from(value))
              .toList();
      double totalIncome = 0;
      double totalExpense = 0;
      final categories = <String, int>{};
      for (final item in values) {
        final amount = (item['amount'] as num?)?.toDouble() ?? 0;
        final type = (item['type'] as String?) ?? 'expense';
        if (type == 'income') {
          totalIncome += amount.abs();
        } else {
          totalExpense += amount.abs();
        }
        final category = item['category'] as String? ?? 'General';
        categories[category] = (categories[category] ?? 0) + 1;
      }

      final topCategory =
          categories.entries.isEmpty
              ? 'General'
              : (categories.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                  .first
                  .key;

      return Summary(
        totalSpent: totalIncome - totalExpense,
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        totalTransactions: values.length,
        topCategory: topCategory,
      );
    } catch (error) {
      throw CacheException('Unable to read dashboard summary');
    }
  }
}
