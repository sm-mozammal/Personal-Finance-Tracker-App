import '../../domain/entities/transaction.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.title,
    required super.amount,
    required super.category,
    required super.type,
    required super.createdAt,
    required super.updatedAt,
    required super.isSynced,
  });

  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      title: entity.title,
      amount: entity.amount,
      category: entity.category,
      type: entity.type,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isSynced: entity.isSynced,
    );
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final createdAt = _parseDate(json['createdAt']) ?? DateTime.now();
    final updatedAt = _parseDate(json['updatedAt']) ?? createdAt;

    return TransactionModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String? ?? 'General',
      type: _parseType(json['type']),
      createdAt: createdAt,
      updatedAt: updatedAt,
      isSynced: json['isSynced'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'type': type.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static TransactionType _parseType(dynamic value) {
    if (value is String) {
      return TransactionType.values.firstWhere(
        (type) => type.name == value,
        orElse: () => TransactionType.expense,
      );
    }
    return TransactionType.expense;
  }
}
