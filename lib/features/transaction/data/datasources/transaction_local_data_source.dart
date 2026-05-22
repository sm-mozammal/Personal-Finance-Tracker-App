import 'package:hive/hive.dart';

import '../../../../core/error/exceptions.dart';
import '../models/transaction_model.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getTransactions();
  Future<TransactionModel?> getTransaction(String id);
  Future<void> cacheTransactions(List<TransactionModel> transactions);
  Future<void> addTransaction(TransactionModel transaction);
  Future<void> updateTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final Box<Map> box;

  TransactionLocalDataSourceImpl(this.box);

  @override
  Future<List<TransactionModel>> getTransactions() async {
    try {
      return box.values
          .map(
            (value) =>
                TransactionModel.fromJson(Map<String, dynamic>.from(value)),
          )
          .toList();
    } catch (error) {
      throw CacheException('Failed to read local cache.');
    }
  }

  @override
  Future<TransactionModel?> getTransaction(String id) async {
    try {
      final value = box.get(id);
      if (value == null) {
        return null;
      }
      return TransactionModel.fromJson(Map<String, dynamic>.from(value));
    } catch (error) {
      throw CacheException('Failed to read transaction locally.');
    }
  }

  @override
  Future<void> cacheTransactions(List<TransactionModel> transactions) async {
    try {
      await box.clear();
      for (final transaction in transactions) {
        await box.put(transaction.id, transaction.toJson());
      }
    } catch (error) {
      throw CacheException('Failed to cache transactions.');
    }
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      await box.put(transaction.id, transaction.toJson());
    } catch (error) {
      throw CacheException('Failed to save transaction locally.');
    }
  }

  @override
  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      await box.put(transaction.id, transaction.toJson());
    } catch (error) {
      throw CacheException('Failed to update transaction locally.');
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    try {
      await box.delete(id);
    } catch (error) {
      throw CacheException('Failed to delete transaction locally.');
    }
  }
}
