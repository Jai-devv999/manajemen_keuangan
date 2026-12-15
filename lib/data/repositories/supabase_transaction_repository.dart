
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../models/transaction_item.dart';
import '../datasources/transaction_remote_data_source.dart';
import 'transaction_repository.dart';

class SupabaseTransactionRepository implements TransactionRepository {
  final TransactionRemoteDataSource _dataSource;

  SupabaseTransactionRepository(this._dataSource);

  @override
  Future<List<Category>> getCategories() async {
    final response = await _dataSource.fetchCategories();

    return response.map((data) => Category.fromMap(data)).toList();
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    final response = await _dataSource.fetchTransactions();

    return response.map((data) => Transaction.fromMap(data)).toList();
  }

  @override
  Future<Transaction?> getTransactionById(int id) async {
    final response = await _dataSource.fetchTransactionById(id);

    if (response == null) return null;

    return Transaction.fromMap(response);
  }

  @override
  Future<Transaction> createTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) async {
    final transactionData = transaction.toMap()
      ..remove('id');

    final response = await _dataSource.insertTransaction(
      transactionData,
    );

    final newId = _readId(response['id']);

    final itemData = items.map((item) {
      return {
        ...item.toMap(),
        'transaction_id': newId,
      };
    }).toList();

    await _dataSource.insertTransactionItems(itemData);

    final createdTransaction = await getTransactionById(newId);

    if (createdTransaction == null) {
      throw StateError('Transaksi berhasil dibuat tetapi tidak ditemukan.');
    }

    return createdTransaction;
  }

  @override
  Future<Transaction> updateTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) async {
    final id = transaction.id;

    if (id == null) {
      throw ArgumentError('ID transaksi tidak boleh kosong.');
    }

    final transactionData = transaction.toMap()
      ..remove('id');

    await _dataSource.updateTransaction(
      id,
      transactionData,
    );

    await _dataSource.deleteTransactionItems(id);

    final itemData = items.map((item) {
      return {
        ...item.toMap(),
        'transaction_id': id,
      };
    }).toList();

    await _dataSource.insertTransactionItems(itemData);

    final updatedTransaction = await getTransactionById(id);

    if (updatedTransaction == null) {
      throw StateError('Transaksi tidak ditemukan setelah diperbarui.');
    }

    return updatedTransaction;
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await _dataSource.deleteTransactionItems(id);

    await _dataSource.deleteTransaction(id);
  }

  int _readId(dynamic value) {
    if (value is int) return value;

    if (value is num) return value.toInt();

    final id = int.tryParse(value?.toString() ?? '');

    if (id == null) {
      throw FormatException('ID transaksi tidak valid: $value');
    }

    return id;
  }
}
