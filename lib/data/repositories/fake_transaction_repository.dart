import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../models/transaction_item.dart';
import '../../models/transaction_type.dart';
import 'transaction_repository.dart';

class FakeTransactionRepository implements TransactionRepository {
  final List<Category> _fakeCategories = [
    Category(id: 1, name: 'Gaji', type: TransactionType.income),
    Category(id: 2, name: 'Investasi', type: TransactionType.income),
    Category(id: 3, name: 'Makanan & Minuman', type: TransactionType.expense),
    Category(id: 4, name: 'Transportasi', type: TransactionType.expense),
    Category(id: 5, name: 'Belanja Bulanan', type: TransactionType.expense),
  ];

  final List<Transaction> _fakeTransactions = [];
  final List<TransactionItem> _fakeItems = [];
  int _txIdCounter = 1;
  int _itemIdCounter = 1;

  @override
  Future<List<Category>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _fakeCategories;
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _fakeTransactions.map((tx) {
      final cat = _fakeCategories.firstWhere((c) => c.id == tx.categoryId);
      final items = _fakeItems.where((i) => i.transactionId == tx.id).toList();
      return Transaction(
        id: tx.id,
        categoryId: tx.categoryId,
        type: tx.type,
        title: tx.title,
        totalAmount: tx.totalAmount,
        transactionDate: tx.transactionDate,
        note: tx.note,
        category: cat,
        items: items,
      );
    }).toList();
  }

  @override
  Future<Transaction?> getTransactionById(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      final tx = _fakeTransactions.firstWhere((t) => t.id == id);
      final cat = _fakeCategories.firstWhere((c) => c.id == tx.categoryId);
      final items = _fakeItems.where((i) => i.transactionId == id).toList();
      return Transaction(
        id: tx.id,
        categoryId: tx.categoryId,
        type: tx.type,
        title: tx.title,
        totalAmount: tx.totalAmount,
        transactionDate: tx.transactionDate,
        note: tx.note,
        category: cat,
        items: items,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Transaction> createTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newId = _txIdCounter++;

    final createdItems = items.map((item) {
      return TransactionItem(
        id: _itemIdCounter++,
        transactionId: newId,
        itemName: item.itemName,
        quantity: item.quantity,
        price: item.price,
      );
    }).toList();

    _fakeItems.addAll(createdItems);

    final total = createdItems.fold<int>(0, (sum, i) => sum + i.subtotal);
    final finalAmount = transaction.type == TransactionType.expense
        ? total
        : transaction.totalAmount;

    final newTx = Transaction(
      id: newId,
      categoryId: transaction.categoryId,
      type: transaction.type,
      title: transaction.title,
      totalAmount: finalAmount,
      transactionDate: transaction.transactionDate,
      note: transaction.note,
      category: _fakeCategories.firstWhere(
        (c) => c.id == transaction.categoryId,
      ),
      items: createdItems,
    );

    _fakeTransactions.add(newTx);
    return newTx;
  }

 
@override
Future<Transaction> updateTransaction(
  Transaction transaction,
  List<TransactionItem> items,
) async {
  await Future.delayed(const Duration(milliseconds: 300));

  // Cek apakah transaksi yang ingin diperbarui tersedia.
  final index = _fakeTransactions.indexWhere(
    (t) => t.id == transaction.id,
  );

  // Jika tidak ditemukan, hentikan proses.
  if (index == -1) {
    throw StateError('Transaksi tidak ditemukan');
  }

  _fakeItems.removeWhere((i) => i.transactionId == transaction.id);

  final updatedItems = items.map((item) {
    return TransactionItem(
      id: _itemIdCounter++,
      transactionId: transaction.id,
      itemName: item.itemName,
      quantity: item.quantity,
      price: item.price,
    );
  }).toList();

  _fakeItems.addAll(updatedItems);

  final total = updatedItems.fold<int>(
    0,
    (sum, i) => sum + i.subtotal,
  );

  final finalAmount = transaction.type == TransactionType.expense
      ? total
      : transaction.totalAmount;

  final updatedTx = Transaction(
    id: transaction.id,
    categoryId: transaction.categoryId,
    type: transaction.type,
    title: transaction.title,
    totalAmount: finalAmount,
    transactionDate: transaction.transactionDate,
    note: transaction.note,
    category: _fakeCategories.firstWhere(
      (c) => c.id == transaction.categoryId,
    ),
    items: updatedItems,
  );

  // Ganti transaksi lama dengan transaksi yang sudah diperbarui.
  _fakeTransactions[index] = updatedTx;

  return updatedTx;
}


  @override
  Future<void> deleteTransaction(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _fakeTransactions.indexWhere(
  (t) => t.id == id,
);

if (index == -1) {
  throw StateError('Transaksi tidak ditemukan');
}
    _fakeTransactions.removeWhere((t) => t.id == id);
    _fakeItems.removeWhere((i) => i.transactionId == id);
  }
}
