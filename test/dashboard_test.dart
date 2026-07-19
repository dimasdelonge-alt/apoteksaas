import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apotek_saas/screens/dashboard_screen.dart';

void main() {
  testWidgets('DashboardScreen renders Umum dashboard', (WidgetTester tester) async {
    // Build screen
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DashboardScreen(type: 'Umum'),
        ),
      ),
    );

    // Verify header title
    expect(find.text('Dashboard Umum'), findsOneWidget);
    expect(find.text('- Ringkasan Penjualan'), findsOneWidget);

    // Verify key metrics exist
    expect(find.text('Total Penjualan'), findsOneWidget);
    expect(find.text('Retur Penjualan'), findsOneWidget);
    expect(find.text('Penjualan Tertolak'), findsOneWidget);

    // Verify database counts
    expect(find.text('Database Pelanggan'), findsOneWidget);
    expect(find.text('Database Supplier'), findsOneWidget);
    expect(find.text('Database Produk'), findsOneWidget);
    expect(find.text('Database Dokter'), findsOneWidget);
  });

  testWidgets('DashboardScreen renders Penjualan dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DashboardScreen(type: 'Penjualan'),
        ),
      ),
    );

    expect(find.text('Dashboard Penjualan'), findsOneWidget);
    expect(find.text('- Riwayat Penjualan'), findsOneWidget);
    expect(find.text('Keuntungan Penjualan'), findsOneWidget);
    expect(find.text('10 Produk Terlaris'), findsOneWidget);
    expect(find.text('10 Pelanggan Terloyal'), findsOneWidget);
  });

  testWidgets('DashboardScreen renders Pembelian dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DashboardScreen(type: 'Pembelian'),
        ),
      ),
    );

    expect(find.text('Dashboard Pembelian'), findsOneWidget);
    expect(find.text('- Status Pembelian'), findsOneWidget);
    expect(find.text('Rencana Pembelian'), findsOneWidget);
    expect(find.text('Pesanan Aktif'), findsNWidgets(2));
    expect(find.text('Hutang Pembelian'), findsOneWidget);
  });

  testWidgets('DashboardScreen renders Persediaan dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DashboardScreen(type: 'Persediaan'),
        ),
      ),
    );

    expect(find.text('Dashboard Persediaan'), findsOneWidget);
    expect(find.text('- Riwayat Persediaan'), findsOneWidget);
    expect(find.text('Penyesuaian Stok'), findsOneWidget);
    expect(find.text('Nilai HPP Stok'), findsOneWidget);
    expect(find.text('Persediaan Akhir (Aset)'), findsOneWidget);
  });
}
