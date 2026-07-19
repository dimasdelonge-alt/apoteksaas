import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apotek_saas/main.dart';

void main() {
  testWidgets('Login screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the login screen shows the "Login Akun" text.
    expect(find.text('Login Akun'), findsOneWidget);
    
    // Verify that the TabBar shows 'Akun Outlet' and 'Akun Pemilik'.
    expect(find.text('Akun Outlet'), findsOneWidget);
    expect(find.text('Akun Pemilik'), findsOneWidget);

    // Verify we have a Login button.
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
