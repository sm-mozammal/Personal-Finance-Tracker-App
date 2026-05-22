import 'package:hive/hive.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/category_breakdown.dart';
import '../../domain/entities/trend.dart';

abstract class AnalyticsLocalDataSource {
  Future<List<TrendPoint>> getTrend();
  Future<List<CategoryBreakdown>> getCategoryBreakdown();
}

class AnalyticsLocalDataSourceImpl implements AnalyticsLocalDataSource {
  final Box<Map> transactionBox;

  AnalyticsLocalDataSourceImpl(this.transactionBox);

  @override
  Future<List<TrendPoint>> getTrend() async {
    try {
      final now = DateTime.now();
      final days =
          List.generate(7, (index) {
            final date = DateTime(now.year, now.month, now.day - index);
            return date;
          }).reversed.toList();

      final values =
          transactionBox.values
              .map((value) => Map<String, dynamic>.from(value))
              .toList();

      final totalsByDate = <DateTime, double>{};
      for (final date in days) {
        totalsByDate[date] = 0;
      }

      for (final item in values) {
        final createdAt = DateTime.parse(item['createdAt'] as String);
        final key = DateTime(createdAt.year, createdAt.month, createdAt.day);
        final type = (item['type'] as String?) ?? 'expense';
        final amount = (item['amount'] as num?)?.toDouble() ?? 0;
        if (type == 'expense' && totalsByDate.containsKey(key)) {
          totalsByDate[key] = (totalsByDate[key] ?? 0) + amount.abs();
        }
      }

      return totalsByDate.entries
          .map((entry) => TrendPoint(date: entry.key, value: entry.value))
          .toList();
    } catch (error) {
      throw CacheException('Unable to compute analytics trend');
    }
  }

  @override
  Future<List<CategoryBreakdown>> getCategoryBreakdown() async {
    try {
      final values =
          transactionBox.values
              .map((value) => Map<String, dynamic>.from(value))
              .toList();

      final totals = <String, double>{};
      for (final item in values) {
        final type = (item['type'] as String?) ?? 'expense';
        if (type != 'expense') {
          continue;
        }
        final category = item['category'] as String? ?? 'General';
        final amount = (item['amount'] as num?)?.toDouble() ?? 0;
        totals[category] = (totals[category] ?? 0) + amount.abs();
      }

      final breakdown =
          totals.entries
              .map(
                (entry) =>
                    CategoryBreakdown(category: entry.key, total: entry.value),
              )
              .toList();
      breakdown.sort((a, b) => b.total.compareTo(a.total));
      return breakdown;
    } catch (error) {
      throw CacheException('Unable to compute category breakdown');
    }
  }
}
