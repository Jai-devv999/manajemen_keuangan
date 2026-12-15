
abstract class TransactionRemoteDataSource {
  Future<List<Map<String, dynamic>>> fetchCategories();

  Future<List<Map<String, dynamic>>> fetchTransactions();

  Future<Map<String, dynamic>?> fetchTransactionById(int id);

  Future<Map<String, dynamic>> insertTransaction(
    Map<String, dynamic> data,
  );

  Future<void> insertTransactionItems(
    List<Map<String, dynamic>> items,
  );

  Future<void> updateTransaction(
    int id,
    Map<String, dynamic> data,
  );

  Future<void> deleteTransactionItems(int transactionId);

  Future<void> deleteTransaction(int id);
}
