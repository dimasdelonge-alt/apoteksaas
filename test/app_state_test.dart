import 'package:flutter_test/flutter_test.dart';
import 'package:apotek_saas/state/app_state.dart';

void main() {
  group('AppState Tests', () {
    late AppState appState;

    setUp(() {
      appState = AppState();
    });

    Product _sampleProduct({
      String code = 'P001',
      String name = 'Paracetamol 500mg',
      int stock = 120,
      double sellingPrice = 5000,
      double purchasePrice = 3500,
    }) {
      return Product(
        code: code,
        name: name,
        category: 'Obat Bebas',
        sellingPrice: sellingPrice,
        purchasePrice: purchasePrice,
        stock: stock,
        unit: 'Strip',
      );
    }

    test('should initialize empty without seed data', () {
      expect(appState.products, isEmpty);
      expect(appState.customers, isEmpty);
      expect(appState.suppliers, isEmpty);
      expect(appState.transactionHistory, isEmpty);
      expect(appState.purchaseInvoices, isEmpty);
      expect(appState.cashAccounts.length, equals(1));
      expect(appState.cashAccounts.first.balance, equals(0));
    });

    test('should add a new product to list', () {
      appState.addProduct(_sampleProduct(code: 'P999', name: 'Obat Sakit Kepala', stock: 50));
      expect(appState.products.length, equals(1));
      expect(appState.products.last.code, equals('P999'));
    });

    test('should not add product with duplicate code SKU', () {
      appState.addProduct(_sampleProduct(code: 'P001'));
      appState.addProduct(_sampleProduct(code: 'P001', name: 'Duplicate'));
      expect(appState.products.length, equals(1));
    });

    test('should manage cart operations', () {
      appState.addProduct(_sampleProduct());
      final product = appState.products.first;

      appState.addToCart(product);
      expect(appState.cart.length, equals(1));
      expect(appState.cart.first.quantity, equals(1));
      expect(appState.cartSubtotal, equals(5000));

      appState.updateCartQuantity(product, 3);
      expect(appState.cart.first.quantity, equals(3));
      expect(appState.cartSubtotal, equals(15000));

      appState.removeFromCart(product);
      expect(appState.cart.length, equals(0));
    });

    test('should calculate tax and totals correctly', () {
      appState.addProduct(_sampleProduct(code: 'P001', sellingPrice: 5000));
      appState.addProduct(_sampleProduct(code: 'P002', name: 'Vitamin C', sellingPrice: 8500, stock: 50));
      final p1 = appState.products[0];
      final p2 = appState.products[1];

      appState.addToCart(p1);
      appState.addToCart(p2);
      appState.discount = 1500;

      expect(appState.cartSubtotal, equals(13500));
      expect(appState.cartTax, equals(1320));
      expect(appState.cartTotal, equals(13320));
    });

    test('should process checkout and reduce stock correctly', () {
      appState.addProduct(_sampleProduct(stock: 120, sellingPrice: 5000, purchasePrice: 3500));
      final p = appState.products.first;
      final double initialProfit = appState.todayProfit;

      appState.addToCart(p);
      appState.updateCartQuantity(p, 10);

      final checkoutSuccess = appState.checkout();
      expect(checkoutSuccess, isTrue);
      expect(p.stock, equals(110));
      expect(appState.cart.length, equals(0));
      expect(appState.todayProfit, equals(initialProfit + 15000));
    });

    test('should fail checkout if stock is insufficient', () {
      appState.addProduct(_sampleProduct(stock: 120));
      final p = appState.products.first;

      appState.addToCart(p);
      appState.updateCartQuantity(p, 10);
      p.stock = 5;

      final checkoutSuccess = appState.checkout();
      expect(checkoutSuccess, isFalse);
      expect(p.stock, equals(5));
    });

    test('checkout posts cash and appears in sales history', () {
      appState.addProduct(_sampleProduct(stock: 50));
      final p = appState.products.first;
      final cashBefore = appState.cashAccounts.first.balance;
      final historyBefore = appState.transactionHistory.length;

      appState.addToCart(p);
      appState.updateCartQuantity(p, 2);
      final total = appState.cartTotal;
      expect(appState.checkout(), isTrue);

      expect(appState.transactionHistory.length, equals(historyBefore + 1));
      expect(appState.transactionHistory.first.items.length, equals(1));
      expect(appState.cashAccounts.first.balance, equals(cashBefore + total));
      expect(
        appState.cashTransactions.any((t) => t.category == 'Penjualan' && t.type == 'Masuk'),
        isTrue,
      );
    });

    test('sales return restores stock and posts refund cash', () {
      appState.addProduct(_sampleProduct(stock: 50));
      final p = appState.products.first;
      final stockBefore = p.stock;
      appState.addToCart(p);
      appState.updateCartQuantity(p, 5);
      expect(appState.checkout(), isTrue);
      expect(p.stock, equals(stockBefore - 5));

      final receipt = appState.transactionHistory.first;
      final cashBefore = appState.cashAccounts.first.balance;
      final ok = appState.addSalesReturn(
        originalReceiptId: receipt.id,
        items: [
          SalesReturnItem(product: p, quantity: 2, unitPrice: p.sellingPrice),
        ],
        refundMethod: 'Tunai',
      );
      expect(ok, isTrue);
      expect(p.stock, equals(stockBefore - 3));
      expect(appState.salesReturns.length, equals(1));
      expect(appState.cashAccounts.first.balance, lessThan(cashBefore));
    });

    test('updateProduct and removeProduct work', () {
      appState.addProduct(_sampleProduct());
      final p = appState.products.first;
      appState.updateProduct(p.copyWith(name: 'Paracetamol Updated', stock: p.stock));
      expect(appState.products.first.name, equals('Paracetamol Updated'));

      final count = appState.products.length;
      appState.removeProduct(p.code);
      expect(appState.products.length, equals(count - 1));
    });
  });
}
