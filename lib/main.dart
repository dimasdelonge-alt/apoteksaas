import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await globalAppState.loadFromDisk();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apotek SaaS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Scroll/gesture lebih nyaman di touch (mobile browser / PWA)
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        scrollbars: true,
      ),
      builder: (context, child) {
        // Hindari text scale ekstrem di mobile browser
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.15),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
