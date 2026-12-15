import 'package:flutter/foundation.dart' hide Category;
import '../data/repositories/transaction_repository.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/transaction_item.dart';
import '../models/transaction_type.dart';

class TransactionViewModel extends ChangeNotifier {
  final TransactionRepository _repository;

  TransactionViewModel(this._repository);

  bool _isLoading = false;
  String? _errorMessage;
  List<Transaction> _transactions = [];
  List<Category> _categories = [];
  TransactionType? _selectedFilterType;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<Category> get categories => List.unmodifiable(_categories);
  TransactionType? get selectedFilterType => _selectedFilterType;

  List<Transaction> get filteredTransactions {
    if (_selectedFilterType == null) {
      return transactions;
    }
    return _transactions
        .where((tx) => tx.type == _selectedFilterType)
        .toList();
  }

  bool get isEmpty =>
      !_isLoading && _errorMessage == null && _transactions.isEmpty;

  int get totalIncome => _transactions
      .where((tx) => tx.type == TransactionType.income)
      .fold<int>(0, (sum, tx) => sum + tx.totalAmount);

  int get totalExpense => _transactions
      .where((tx) => tx.type == TransactionType.expense)
      .fold<int>(0, (sum, tx) => sum + tx.totalAmount);

  int get balance => totalIncome - totalExpense;

  void setFilterType(TransactionType? type) {
    _selectedFilterType = type;
    notifyListeners();
  }

  Future<void> loadInitialData() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final results = await Future.wait([
        _repository.getCategories(),
        _repository.getTransactions(),
      ]);
      _categories = results[0] as List<Category>;
      _transactions = results[1] as List<Transaction>;
    } catch (e) {
      _errorMessage = 'Gagal memuat data awal: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadTransactions() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _transactions = await _repository.getTransactions();
    } catch (e) {
      _errorMessage = 'Gagal memuat transaksi: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) async {
    final validationError = _validateTransaction(transaction, items);
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorMessage = null;
    try {
      await _repository.createTransaction(transaction, items);
      _transactions = await _repository.getTransactions();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan transaksi: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> editTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) async {
    final validationError = _validateTransaction(transaction, items);
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorMessage = null;
    try {
      await _repository.updateTransaction(transaction, items);
      _transactions = await _repository.getTransactions();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui transaksi: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> removeTransaction(int id) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _repository.deleteTransaction(id);
      _transactions = await _repository.getTransactions();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus transaksi: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String? _validateTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) {
    if (transaction.title.trim().isEmpty) {
      return 'Judul transaksi tidak boleh kosong.';
    }
    if (transaction.categoryId <= 0) {
      return 'Kategori transaksi wajib dipilih.';
    }

    if (transaction.type == TransactionType.expense) {
      if (items.isEmpty) {
        return 'Transaksi pengeluaran minimal memiliki 1 item.';
      }
      for (final item in items) {
        if (item.itemName.trim().isEmpty) {
          return 'Nama item pengeluaran tidak boleh kosong.';
        }
        if (item.quantity <= 0 || item.price <= 0) {
          return 'Jumlah dan harga item harus lebih dari 0.';
        }
      }
      final totalItems = items.fold<int>(0, (sum, item) => sum + item.subtotal);
      if (totalItems <= 0) {
        return 'Total pengeluaran harus lebih dari 0.';
      }
    } else {
      if (transaction.totalAmount <= 0) {
        return 'Nominal pemasukan harus lebih dari 0.';
      }
    }

    return null;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}