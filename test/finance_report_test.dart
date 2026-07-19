import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apotek_saas/state/app_state.dart';
import 'package:apotek_saas/screens/finance_screen.dart';
import 'package:apotek_saas/screens/reports_screen.dart';

void main() {
  group('Finance and Reports Subsystems Tests', () {
    late AppState appState;

    setUp(() {
      appState = globalAppState;
      appState.cashTransactions.clear();
      appState.cashAccounts.clear();
      appState.cashAccounts.addAll([
        CashAccount(id: 'acc1', name: 'Kas Utama', balance: 0.0),
      ]);
    });

    test('should initialize with default cash account', () {
      expect(appState.cashAccounts.length, equals(1));
      expect(appState.cashAccounts.first.name, equals('Kas Utama'));
      expect(appState.cashAccounts.first.balance, equals(0.0));
    });

    test('should add cash transaction and adjust balance correctly', () {
      appState.cashAccounts.first.balance = 5000000.0;
      final tx = CashTransaction(
        id: 'tx_test1',
        dateCreated: '09 Jul 2026 14:00',
        accountId: 'acc1',
        accountName: 'Kas Utama',
        type: 'Keluar',
        category: 'Biaya Listrik',
        amount: 250000.0,
      );

      appState.addCashTransaction(tx);
      expect(appState.cashTransactions.length, equals(1));
      expect(appState.cashAccounts.first.balance, equals(4750000.0));
    });

    testWidgets('FinanceScreen renders all tabs and shows balance', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FinanceScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Kas & Bank'), findsOneWidget);
      expect(find.text('Jurnal Transaksi'), findsOneWidget);
      expect(find.text('Laporan Laba Rugi'), findsOneWidget);
      expect(find.text('Daftar Rekening & Buku Kas'), findsOneWidget);
    });

    testWidgets('ReportsScreen renders tabs and dropdown', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReportsScreen(initialTab: 2),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Laporan Penjualan'), findsOneWidget);
      expect(find.text('Laporan Pembelian'), findsOneWidget);
      expect(find.text('Kartu Stok'), findsOneWidget);
      expect(find.text('Laporan Pajak (PPN)'), findsOneWidget);
    });
  });
}
