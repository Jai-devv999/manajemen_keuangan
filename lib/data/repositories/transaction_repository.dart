import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../models/transaction_item.dart';

abstract class TransactionRepository {
  Future<List<Category>> getCategories();
  Future<List<Transaction>> getTransactions();
  Future<Transaction?> getTransactionById(int id);
  Future<Transaction> createTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  );
  Future<Transaction> updateTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  );
  Future<void> deleteTransaction(int id);
}
