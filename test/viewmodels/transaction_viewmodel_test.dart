import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_keuangan/data/repositories/fake_transaction_repository.dart';
import 'package:manajemen_keuangan/models/transaction.dart';
import 'package:manajemen_keuangan/models/transaction_item.dart';
import 'package:manajemen_keuangan/models/transaction_type.dart';
import 'package:manajemen_keuangan/viewmodels/transaction_viewmodel.dart';

void main() {
  late FakeTransactionRepository fakeRepo;
  late TransactionViewModel viewModel;

  setUp(() {
    fakeRepo = FakeTransactionRepository();
    viewModel = TransactionViewModel(fakeRepo);
  });

  test('kondisi awal data kosong dan isEmpty bernilai true', () async {
    await viewModel.loadTransactions();

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.transactions, isEmpty);
    expect(viewModel.isEmpty, isTrue);
    expect(viewModel.balance, 0);
  });

  test('gagal tambah transaksi jika judul kosong atau nominal tidak valid', () async {
    final invalidTx = Transaction(
      id: 0,
      categoryId: 1,
      type: TransactionType.income,
      title: '   ',
      totalAmount: 0,
      transactionDate: DateTime(2026, 12, 16),
      note: null,
    );

    final result = await viewModel.addTransaction(invalidTx, []);

    expect(result, isFalse);
    expect(viewModel.errorMessage, isNotNull);
    expect(viewModel.transactions, isEmpty);
  });

  test('tambah pemasukan dan pengeluaran memperbarui total dan saldo', () async {
    final incomeTx = Transaction(
      id: 0,
      categoryId: 1,
      type: TransactionType.income,
      title: 'Gaji Bulanan',
      totalAmount: 5000000,
      transactionDate: DateTime(2026, 12, 16),
      note: 'Gaji utama',
    );

    final expenseTx = Transaction(
      id: 0,
      categoryId: 3,
      type: TransactionType.expense,
      title: 'Makan Siang',
      totalAmount: 0,
      transactionDate: DateTime(2026, 12, 16),
      note: null,
    );

    final items = [
      TransactionItem(
        id: 0,
        transactionId: 0,
        itemName: 'Nasi & Lauk',
        quantity: 2,
        price: 25000,
      ),
    ];

    expect(await viewModel.addTransaction(incomeTx, []), isTrue);
    expect(await viewModel.addTransaction(expenseTx, items), isTrue);

    expect(viewModel.transactions.length, 2);
    expect(viewModel.totalIncome, 5000000);
    expect(viewModel.totalExpense, 50000);
    expect(viewModel.balance, 4950000);
  });
}