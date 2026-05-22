import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendarc/features/transaction/domain/entities/transaction.dart';
import 'package:spendarc/features/transaction/presentation/widgets/transaction_list.dart';

void main() {
  testWidgets('TransactionList renders items', (WidgetTester tester) async {
    final items = [
      TransactionEntity(
        id: '1',
        title: 'Grocery',
        amount: 120,
        category: 'Food',
        type: TransactionType.expense,
        createdAt: DateTime(2024, 1, 2),
        updatedAt: DateTime(2024, 1, 2),
        isSynced: true,
      ),
      TransactionEntity(
        id: '2',
        title: 'Ride',
        amount: 45,
        category: 'Transport',
        type: TransactionType.expense,
        createdAt: DateTime(2024, 1, 3),
        updatedAt: DateTime(2024, 1, 3),
        isSynced: false,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionList(transactions: items, onDelete: (_) {}),
        ),
      ),
    );

    expect(find.text('Grocery'), findsOneWidget);
    expect(find.text('Ride'), findsOneWidget);
  });
}
