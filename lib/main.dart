import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ui/dashboard_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seeder Monitor',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF3F5F7), // Off-white modern background
        primaryColor: const Color(0xFF0F6E3B), // Dark green from the reference UI
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F6E3B),
          primary: const Color(0xFF0F6E3B),
          secondary: const Color(0xFF19854B), // Slightly lighter green
          surface: const Color(0xFFF3F5F7),
        ),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
