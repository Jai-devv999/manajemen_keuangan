
import 'package:supabase_flutter/supabase_flutter.dart';

import 'transaction_remote_data_source.dart';

class SupabaseTransactionDataSource
    implements TransactionRemoteDataSource {
  final SupabaseClient _client;

  SupabaseTransactionDataSource(this._client);

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async {
    final response = await _client
        .from('categories')
        .select()
        .order('name', ascending: true);

    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchTransactions() async {
    final response = await _client
        .from('transactions')
        .select('*, categories(*), transaction_items(*)')
        .order('transaction_date', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<Map<String, dynamic>?> fetchTransactionById(int id) async {
    final response = await _client
        .from('transactions')
        .select('*, categories(*), transaction_items(*)')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;

    return Map<String, dynamic>.from(response);
  }

  @override
  Future<Map<String, dynamic>> insertTransaction(
    Map<String, dynamic> data,
  ) async {
    final response = await _client
        .from('transactions')
        .insert(data)
        .select()
        .single();

    return Map<String, dynamic>.from(response);
  }

  @override
  Future<void> insertTransactionItems(
    List<Map<String, dynamic>> items,
  ) async {
    if (items.isEmpty) return;

    await _client.from('transaction_items').insert(items);
  }

  @override
  Future<void> updateTransaction(
    int id,
    Map<String, dynamic> data,
  ) async {
    await _client
        .from('transactions')
        .update(data)
        .eq('id', id);
  }

  @override
  Future<void> deleteTransactionItems(int transactionId) async {
    await _client
        .from('transaction_items')
        .delete()
        .eq('transaction_id', transactionId);
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await _client
        .from('transactions')
        .delete()
        .eq('id', id);
  }
}
