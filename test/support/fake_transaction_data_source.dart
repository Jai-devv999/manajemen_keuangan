
import 'package:manajemen_keuangan/data/datasources/transaction_remote_data_source.dart';

class FakeTransactionDataSource implements TransactionRemoteDataSource {
  final List<Map<String, dynamic>> categories = [
    {'id': 1, 'name': 'Gaji', 'type': 'income'},
    {'id': 2, 'name': 'Makanan & Minuman', 'type': 'expense'},
  ];

  final List<Map<String, dynamic>> transactions = [];
  final List<Map<String, dynamic>> items = [];

  int nextTransactionId = 1;
  int nextItemId = 1;
  bool shouldThrow = false;

  void _checkError() {
    if (shouldThrow) {
      throw Exception('Simulasi kegagalan data source');
    }
  }

  Map<String, dynamic> _withRelations(
    Map<String, dynamic> row,
  ) {
    final category = categories.firstWhere(
      (item) => item['id'] == row['category_id'],
    );

    final relatedItems = items
        .where((item) => item['transaction_id'] == row['id'])
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    return {
      ...row,
      'categories': Map<String, dynamic>.from(category),
      'transaction_items': relatedItems,
    };
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async {
    _checkError();

    return categories
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> fetchTransactions() async {
    _checkError();

    return transactions.map(_withRelations).toList();
  }

  @override
  Future<Map<String, dynamic>?> fetchTransactionById(int id) async {
    _checkError();

    final index = transactions.indexWhere(
      (row) => row['id'] == id,
    );

    if (index == -1) return null;

    return _withRelations(transactions[index]);
  }

  @override
  Future<Map<String, dynamic>> insertTransaction(
    Map<String, dynamic> data,
  ) async {
    _checkError();

    final row = {
      ...data,
      'id': nextTransactionId++,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };

    transactions.add(row);

    return Map<String, dynamic>.from(row);
  }

  @override
  Future<void> insertTransactionItems(
    List<Map<String, dynamic>> newItems,
  ) async {
    _checkError();

    for (final item in newItems) {
      items.add({
        ...item,
        'id': nextItemId++,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    }
  }

  @override
  Future<void> updateTransaction(
    int id,
    Map<String, dynamic> data,
  ) async {
    _checkError();

    final index = transactions.indexWhere(
      (row) => row['id'] == id,
    );

    if (index == -1) {
      throw StateError('Transaksi tidak ditemukan');
    }

    transactions[index] = {
      ...transactions[index],
      ...data,
      'id': id,
    };
  }

  @override
  Future<void> deleteTransactionItems(int transactionId) async {
    _checkError();

    items.removeWhere(
      (item) => item['transaction_id'] == transactionId,
    );
  }

  @override
  Future<void> deleteTransaction(int id) async {
    _checkError();

    transactions.removeWhere(
      (row) => row['id'] == id,
    );
  }
}
