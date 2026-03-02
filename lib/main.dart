import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/home/presentation/pages/home_page.dart'; //*
import 'features/auth/presentation/providers/auth_providers.dart'; //*
import 'shared/theme/theme_controller.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget { //*
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) { //*
    final authState = ref.watch(authProvider); //*

    return AnimatedBuilder(
      animation: ThemeController(),
      builder: (context, child) {
        return MaterialApp(
          title: 'Netuno Cloud Storage',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeController().themeMode,
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF7FAFC), // AppColors.homeBackground
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            cardColor: const Color(0xFFF7FAFC),
            useMaterial3: true,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Color(0xFF0D141C)), // AppColors.darkText
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212), // Dark background
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple, 
              brightness: Brightness.dark,
              surface: const Color(0xFF1E1E1E),
            ),
            cardColor: const Color(0xFF1E1E1E), // Slightly lighter than background
            useMaterial3: true,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Color(0xFFE3E3E3)),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          home: authState.when( //*
            data: (user) => user != null ? HomePage() : AuthPage(), //*
            loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())), //*
            error: (e, s) => AuthPage(), //*
          ),
        );
      },
    );
  }
}
