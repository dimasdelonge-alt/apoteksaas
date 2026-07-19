import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apotek_saas/screens/purchase_invoice_screen.dart';
import 'package:apotek_saas/state/app_state.dart';

void main() {
  group('Distributor Purchase Invoices Tests', () {
    late AppState appState;

    setUp(() {
      appState = AppState();
    });

    test('should initialize with empty purchase invoices', () {
      expect(appState.purchaseInvoices, isEmpty);
      expect(appState.products, isEmpty);
    });

    test('should add new purchase invoice and increment product stock', () {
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

      final item = PurchaseInvoiceItem(
        product: product,
        quantity: 50,
        purchasePrice: 4000,
      );

      final invoice = PurchaseInvoice(
        id: 'PINV-TEST-999',
        invoiceNumber: 'INV/TEST/999',
        distributorName: 'Supplier Test',
        date: DateTime.now(),
        items: [item],
        subtotal: 200000,
        tax: 22000,
        total: 222000,
        isPaid: true,
      );

      appState.addPurchaseInvoice(invoice);

      expect(appState.purchaseInvoices.length, equals(1));
      expect(appState.purchaseInvoices.first.invoiceNumber, equals('INV/TEST/999'));
      expect(product.stock, equals(170));
    });

    testWidgets('PurchaseInvoiceScreen renders empty list UI', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PurchaseInvoiceScreen(),
          ),
        ),
      );

      expect(find.text('Belanja Distributor (Faktur Pembelian)'), findsOneWidget);
      expect(find.text('Tambah Faktur'), findsOneWidget);
    });
  });
}
