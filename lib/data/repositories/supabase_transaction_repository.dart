import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../models/transaction_item.dart';
import 'transaction_repository.dart';

class SupabaseTransactionRepository implements TransactionRepository {
  final SupabaseClient _client;

  SupabaseTransactionRepository(this._client);

  @override
  Future<List<Category>> getCategories() async {
    final response = await _client
        .from('categories')
        .select()
        .order('name', ascending: true);
    return (response as List).map((map) => Category.fromMap(map)).toList();
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    final response = await _client
        .from('transactions')
        .select('*, categories(*), transaction_items(*)')
        .order('transaction_date', ascending: false);
    return (response as List).map((map) => Transaction.fromMap(map)).toList();
  }

  @override
  Future<Transaction?> getTransactionById(int id) async {
    final response = await _client
        .from('transactions')
        .select('*, categories(*), transaction_items(*)')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return Transaction.fromMap(response);
  }

  @override
  Future<Transaction> createTransaction(Transaction transaction, List<TransactionItem> items) async {
    // 1. Insert Transaction Utama
    final txData = transaction.toMap();
    final txResponse = await _client
        .from('transactions')
        .insert(txData)
        .select()
        .single();
    
    final createdTxId = int.parse(txResponse['id'].toString());

    // 2. Insert Items jika ada
    if (items.isNotEmpty) {
      final itemsData = items.map((item) {
        final m = item.toMap();
        m['transaction_id'] = createdTxId;
        return m;
      }).toList();
      
      await _client.from('transaction_items').insert(itemsData);
    }

    final fullTx = await getTransactionById(createdTxId);
    return fullTx!;
  }

  @override
  Future<Transaction> updateTransaction(Transaction transaction, List<TransactionItem> items) async {
    final txId = transaction.id!;

    // 1. Update Transaction utama
    await _client
        .from('transactions')
        .update(transaction.toMap())
        .eq('id', txId);

    // 2. Hapus item lama lalu masukkan item baru
    await _client
        .from('transaction_items')
        .delete()
        .eq('transaction_id', txId);

    if (items.isNotEmpty) {
      final itemsData = items.map((item) {
        final m = item.toMap();
        m['transaction_id'] = txId;
        return m;
      }).toList();

      await _client.from('transaction_items').insert(itemsData);
    }

    final fullTx = await getTransactionById(txId);
    return fullTx!;
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await _client
        .from('transactions')
        .delete()
        .eq('id', id);
  }
}