import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apotek_saas/screens/purchase_return_screen.dart';
import 'package:apotek_saas/state/app_state.dart';

void main() {
  group('Purchase Returns Tests', () {
    late AppState appState;

    setUp(() {
      appState = AppState();
    });

    test('should initialize with empty purchase returns list', () {
      expect(appState.purchaseReturns.length, equals(0));
    });

    test('should add a new purchase return and deduct product stock', () {
      final product = Product(
        code: 'P001',
        name: 'Paracetamol 500mg',
        category: 'Obat Bebas',
        sellingPrice: 5000,
        purchasePrice: 3500,
        stock: 120,
        unit: 'Strip',
      );
      appState.addProduct(product);
      expect(product.stock, equals(120));

      final item = PurchaseReturnItem(
        product: product,
        expiredDate: '2029-01-01',
        batchNumber: 'EW82',
        quantity: 20,
        unitName: 'STRIP',
        purchaseCost: 3500,
        returnPrice: 3500,
        warehouseStock: 120,
      );

      final ret = PurchaseReturn(
        id: 'RET-TEST-001',
        returnDate: DateTime.now(),
        invoiceNumber: 'INV-TEST-001',
        supplierName: 'Supplier Test',
        warehouse: 'Gudang Utama',
        paymentMethod: 'Akun Kas',
        targetAccount: 'Kas Utama',
        notes: 'Retur 20 strip',
        items: [item],
        totalAmount: 70000.0,
      );

      appState.addPurchaseReturn(ret);

      expect(appState.purchaseReturns.length, equals(1));
      expect(appState.purchaseReturns.first.invoiceNumber, equals('INV-TEST-001'));
      expect(product.stock, equals(100));
    });

    testWidgets('PurchaseReturnScreen renders list view', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PurchaseReturnScreen(),
          ),
        ),
      );

      expect(find.text('Retur Pembelian'), findsWidgets);
      expect(find.text('Data tidak ditemukan'), findsOneWidget);
    });
  });
}
