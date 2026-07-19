import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apotek_saas/screens/customer_screen.dart';
import 'package:apotek_saas/screens/salesman_screen.dart';
import 'package:apotek_saas/screens/doctor_screen.dart';
import 'package:apotek_saas/screens/supplier_screen.dart';
import 'package:apotek_saas/state/app_state.dart';

void main() {
  group('Kontak Submenus Tests', () {
    late AppState appState;

    setUp(() {
      appState = AppState();
    });

    test('should initialize empty contacts', () {
      expect(appState.customers, isEmpty);
      expect(appState.salesmen, isEmpty);
      expect(appState.doctors, isEmpty);
      expect(appState.suppliers, isEmpty);
    });

    test('should add/update/remove customer correctly', () {
      final c = Customer(
        id: 'c-test',
        dateCreated: '09 Jul 2026 09:00',
        name: 'TEST CUSTOMER',
        emrNumber: 'EMR000999',
        code: 'CUS000999',
        phone: '0812345',
      );

      appState.addCustomer(c);
      expect(appState.customers.length, equals(1));

      final updated = Customer(
        id: 'c-test',
        dateCreated: '09 Jul 2026 09:00',
        name: 'TEST CUSTOMER UPDATED',
        emrNumber: 'EMR000999',
        code: 'CUS000999',
        phone: '0812345',
      );
      appState.updateCustomer(updated);
      expect(appState.customers.last.name, equals('TEST CUSTOMER UPDATED'));

      appState.removeCustomer('c-test');
      expect(appState.customers, isEmpty);
    });

    testWidgets('CustomerScreen renders empty list UI', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomerScreen(),
          ),
        ),
      );

      expect(find.text('Daftar Pelanggan'), findsOneWidget);
      expect(find.text('Pelanggan Baru'), findsOneWidget);
    });

    testWidgets('SalesmanScreen renders list after add', (WidgetTester tester) async {
      globalAppState.addSalesman(Salesman(id: 's1', dateCreated: '12 Jun 2025', name: 'Dian', code: 'SLS001', phone: '08123'));
      globalAppState.addSalesman(Salesman(id: 's2', dateCreated: '15 Jul 2024', name: 'Rita', code: 'SLS002', phone: '08129'));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SalesmanScreen(),
          ),
        ),
      );

      expect(find.text('Sales/Pelayan'), findsWidgets);
      expect(find.text('Sales/Pelayan Baru'), findsOneWidget);
      expect(find.text('Dian'), findsOneWidget);
      expect(find.text('Rita'), findsOneWidget);

      globalAppState.removeSalesman('s1');
      globalAppState.removeSalesman('s2');
    });

    testWidgets('DoctorScreen renders list after add', (WidgetTester tester) async {
      globalAppState.addDoctor(Doctor(id: 'd1', dateCreated: '10 Jan 2025', name: 'Dr. Andi Wijaya', phone: '082155551234'));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DoctorScreen(),
          ),
        ),
      );

      expect(find.text('Dr. Andi Wijaya'), findsOneWidget);
      globalAppState.removeDoctor('d1');
    });

    testWidgets('SupplierScreen renders empty list UI', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SupplierScreen(),
          ),
        ),
      );

      expect(find.textContaining('Supplier'), findsWidgets);
    });
  });
}
