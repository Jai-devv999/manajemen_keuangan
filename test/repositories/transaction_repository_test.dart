import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_keuangan/data/repositories/fake_transaction_repository.dart';
import 'package:manajemen_keuangan/models/transaction.dart';
import 'package:manajemen_keuangan/models/transaction_item.dart';
import 'package:manajemen_keuangan/models/transaction_type.dart';

void main() {
  late FakeTransactionRepository repository;

  setUp(() {
    repository = FakeTransactionRepository();
  });

  group('Unit Test - Transaction Repository', () {
    test('Mengambil daftar kategori default', () async {
      final categories = await repository.getCategories();
      expect(categories, isNotEmpty);
      expect(categories.any((c) => c.name == 'Gaji'), true);
    });

    test('Mengambil daftar transaksi awalnya kosong', () async {
      final txList = await repository.getTransactions();
      expect(txList, isEmpty);
    });

    test('Menambah transaksi baru beserta item', () async {
      final dummyTx = Transaction(
        categoryId: 3, // Makanan
        type: TransactionType.expense,
        title: 'Makan Siang Tim',
        totalAmount: 0, // dihitung dari item
        transactionDate: DateTime.now(),
      );

      final dummyItems = [
        TransactionItem(itemName: 'Nasi Goreng', quantity: 2, price: 25000),
        TransactionItem(itemName: 'Es Teh', quantity: 2, price: 5000),
      ];

      final created = await repository.createTransaction(dummyTx, dummyItems);

      expect(created.id, isNotNull);
      expect(created.totalAmount, equals(60000)); // (2*25000) + (2*5000)
      expect(created.items.length, equals(2));

      final txList = await repository.getTransactions();
      expect(txList.length, equals(1));
    });

    test('Mengubah transaksi yang sudah ada', () async {
      final dummyTx = Transaction(
        categoryId: 3,
        type: TransactionType.expense,
        title: 'Makan',
        totalAmount: 0,
        transactionDate: DateTime.now(),
      );
      final item = TransactionItem(itemName: 'Bakso', quantity: 1, price: 15000);
      
      final created = await repository.createTransaction(dummyTx, [item]);

      final updatedTx = Transaction(
        id: created.id,
        categoryId: created.categoryId,
        type: created.type,
        title: 'Makan Malam Update',
        totalAmount: 0,
        transactionDate: created.transactionDate,
      );

      final updatedItems = [
        TransactionItem(itemName: 'Bakso Jumbo', quantity: 2, price: 20000),
      ];

      final result = await repository.updateTransaction(updatedTx, updatedItems);

      expect(result.title, equals('Makan Malam Update'));
      expect(result.totalAmount, equals(40000));
    });

    test('Menghapus transaksi', () async {
      final dummyTx = Transaction(
        categoryId: 1,
        type: TransactionType.income,
        title: 'Gaji Bulanan',
        totalAmount: 5000000,
        transactionDate: DateTime.now(),
      );
      final created = await repository.createTransaction(dummyTx, []);

      await repository.deleteTransaction(created.id!);
      
      final txList = await repository.getTransactions();
      expect(txList, isEmpty);
    });
  });
}