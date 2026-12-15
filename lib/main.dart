import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/fake_transaction_repository.dart';
import 'viewmodels/transaction_viewmodel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TransactionViewModel>(
      create: (_) =>
          TransactionViewModel(FakeTransactionRepository())..loadInitialData(),
      child: MaterialApp(
        title: 'Manajemen Keuangan',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const Scaffold(
          body: Center(
            child: Text('Manajemen Keuangan - ViewModel Siap'),
          ),
        ),
      ),
    );
  }
}