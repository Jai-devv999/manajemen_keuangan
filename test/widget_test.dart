import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_keuangan/main.dart';

void main() {
  testWidgets('MyApp tampil tanpa error', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Manajemen Keuangan - ViewModel Siap'), findsOneWidget);
  });
}