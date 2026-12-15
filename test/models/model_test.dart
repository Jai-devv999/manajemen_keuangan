
import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_keuangan/models/category.dart';
import 'package:manajemen_keuangan/models/transaction.dart';
import 'package:manajemen_keuangan/models/transaction_item.dart';
import 'package:manajemen_keuangan/models/transaction_type.dart';

void main() {
  group('Category Model', () {
    test('fromMap dan toMap', () {
      final category = Category.fromMap({
        'id': 1,
        'name': 'Gaji',
        'type': 'income',
      });

      expect(category.id, 1);
      expect(category.name, 'Gaji');
      expect(category.type, TransactionType.income);
      expect(category.toMap()['name'], 'Gaji');
    });
  });

  group('TransactionItem Model', () {
    test('fromMap, toMap dan subtotal', () {
      final item = TransactionItem.fromMap({
        'id': 4,
        'transaction_id': 2,
        'item_name': 'Buku',
        'quantity': 3,
        'price': 10000,
      });

      expect(item.id, 4);
      expect(item.transactionId, 2);
      expect(item.subtotal, 30000);
      expect(item.toMap()['item_name'], 'Buku');
    });
  });

  group('Transaction Model', () {
    test('membaca transaksi beserta relasi', () {
      final transaction = Transaction.fromMap({
        'id': 10,
        'category_id': 2,
        'type': 'expense',
        'title': 'Belanja',
        'total_amount': 30000,
        'transaction_date': '2026-12-01T10:00:00.000Z',
        'note': 'Bulanan',
        'categories': {
          'id': 2,
          'name': 'Belanja',
          'type': 'expense',
        },
        'transaction_items': [
          {
            'id': 1,
            'transaction_id': 10,
            'item_name': 'Sabun',
            'quantity': 2,
            'price': 15000,
          },
        ],
      });

      expect(transaction.id, 10);
      expect(transaction.category?.name, 'Belanja');
      expect(transaction.items, hasLength(1));
      expect(transaction.items.single.subtotal, 30000);
      expect(transaction.toMap()['category_id'], 2);
    });

    test('membaca transaksi tanpa relasi', () {
      final transaction = Transaction.fromMap({
        'id': 11,
        'category_id': 1,
        'type': 'income',
        'title': 'Bonus',
        'total_amount': 100000,
        'transaction_date': '2026-12-01T10:00:00.000Z',
        'note': null,
        'categories': null,
        'transaction_items': [],
      });

      expect(transaction.category, isNull);
      expect(transaction.items, isEmpty);
      expect(transaction.note, isNull);
    });
  });
}
