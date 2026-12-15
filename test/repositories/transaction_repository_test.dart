
import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_keuangan/data/repositories/fake_transaction_repository.dart';
import 'package:manajemen_keuangan/data/repositories/supabase_transaction_repository.dart';
import 'package:manajemen_keuangan/data/repositories/transaction_repository.dart';
import 'package:manajemen_keuangan/models/transaction.dart';
import 'package:manajemen_keuangan/models/transaction_item.dart';
import 'package:manajemen_keuangan/models/transaction_type.dart';

import '../support/fake_transaction_data_source.dart';

void main() {
  group('SupabaseTransactionRepository', () {
    late FakeTransactionDataSource dataSource;
    late TransactionRepository repository;

    setUp(() {
      dataSource = FakeTransactionDataSource();
      repository = SupabaseTransactionRepository(dataSource);
    });

    test('mengambil kategori', () async {
      final result = await repository.getCategories();

      expect(result, hasLength(2));
      expect(result.first.name, 'Gaji');
      expect(result.first.type, TransactionType.income);
    });

    test('mengambil transaksi kosong', () async {
      expect(await repository.getTransactions(), isEmpty);
    });

    test('mencari transaksi yang tidak ditemukan', () async {
      expect(await repository.getTransactionById(99), isNull);
    });

    test('menambahkan transaksi dan item', () async {
      final result = await repository.createTransaction(
        _expense(),
        [
          TransactionItem(
            itemName: 'Nasi Goreng',
            quantity: 2,
            price: 15000,
          ),
          TransactionItem(
            itemName: 'Es Teh',
            quantity: 2,
            price: 5000,
          ),
        ],
      );

      expect(result.id, 1);
      expect(result.category?.name, 'Makanan & Minuman');
      expect(result.items, hasLength(2));
      expect(result.items.first.transactionId, result.id);
    });

    test('menambahkan transaksi tanpa item', () async {
      final result = await repository.createTransaction(
        Transaction(
          categoryId: 1,
          type: TransactionType.income,
          title: 'Gaji bulanan',
          totalAmount: 5000000,
          transactionDate: DateTime.utc(2026, 12, 1),
        ),
        [],
      );

      expect(result.totalAmount, 5000000);
      expect(result.items, isEmpty);
    });

    test('memperbarui transaksi dan item', () async {
      final created = await repository.createTransaction(
        _expense(),
        [
          TransactionItem(
            itemName: 'Mie',
            quantity: 1,
            price: 10000,
          ),
        ],
      );

      final updated = await repository.updateTransaction(
        Transaction(
          id: created.id,
          categoryId: 2,
          type: TransactionType.expense,
          title: 'Makan malam',
          totalAmount: 25000,
          transactionDate: DateTime.utc(2026, 12, 2),
        ),
        [
          TransactionItem(
            itemName: 'Bakso',
            quantity: 1,
            price: 25000,
          ),
        ],
      );

      expect(updated.title, 'Makan malam');
      expect(updated.items, hasLength(1));
      expect(updated.items.single.itemName, 'Bakso');
      expect(dataSource.items, hasLength(1));
    });

    test('menolak update tanpa ID', () async {
      await expectLater(
        repository.updateTransaction(_expense(), []),
        throwsArgumentError,
      );
    });

    test('menghapus transaksi beserta item', () async {
      final created = await repository.createTransaction(
        _expense(),
        [
          TransactionItem(
            itemName: 'Roti',
            quantity: 1,
            price: 8000,
          ),
        ],
      );

      await repository.deleteTransaction(created.id!);

      expect(
        await repository.getTransactionById(created.id!),
        isNull,
      );

      expect(dataSource.items, isEmpty);
    });

    test('meneruskan error dari data source', () async {
      dataSource.shouldThrow = true;

      await expectLater(
        repository.getCategories(),
        throwsException,
      );
    });
  });

  group('FakeTransactionRepository', () {
    late FakeTransactionRepository repository;

    setUp(() {
      repository = FakeTransactionRepository();
    });

    test('menyediakan kategori awal', () async {
      final categories = await repository.getCategories();

      expect(categories, isNotEmpty);
      expect(
        categories.any((category) => category.name == 'Gaji'),
        isTrue,
      );
    });

    test('melakukan CRUD transaksi', () async {
      final created = await repository.createTransaction(
        Transaction(
          categoryId: 3,
          type: TransactionType.expense,
          title: 'Makan siang',
          totalAmount: 0,
          transactionDate: DateTime.utc(2026, 12, 1),
        ),
        [
          TransactionItem(
            itemName: 'Nasi',
            quantity: 2,
            price: 12000,
          ),
        ],
      );

      expect(created.totalAmount, 24000);

      final updated = await repository.updateTransaction(
        Transaction(
          id: created.id,
          categoryId: created.categoryId,
          type: created.type,
          title: 'Makan diperbarui',
          totalAmount: 0,
          transactionDate: created.transactionDate,
        ),
        [
          TransactionItem(
            itemName: 'Nasi',
            quantity: 1,
            price: 15000,
          ),
        ],
      );

      expect(updated.totalAmount, 15000);

      await repository.deleteTransaction(created.id!);

      expect(await repository.getTransactions(), isEmpty);
    });

    test('menolak update transaksi yang tidak ada', () async {
      await expectLater(
        repository.updateTransaction(
          Transaction(
            id: 999,
            categoryId: 3,
            type: TransactionType.expense,
            title: 'Tidak ada',
            totalAmount: 0,
            transactionDate: DateTime.now(),
          ),
          [],
        ),
        throwsStateError,
      );
    });
  });
}

Transaction _expense() {
  return Transaction(
    categoryId: 2,
    type: TransactionType.expense,
    title: 'Makan siang',
    totalAmount: 40000,
    transactionDate: DateTime.utc(2026, 12, 1),
  );
}
