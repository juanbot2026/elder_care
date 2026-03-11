import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/login_screen.dart';
import 'screens/elder_list_screen.dart';
import 'screens/elder_detail_screen.dart';
import 'screens/elder_form_screen.dart';

void main() {
  runApp(const ElderCareApp());
}

// GoRouter configuration
final GoRouter router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const ElderListScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const ElderListScreen(),
    ),
    GoRoute(
      path: '/elder/add',
      builder: (context, state) => const ElderFormScreen(),
    ),
    GoRoute(
      path: '/elder/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return ElderDetailScreen(elderId: id);
      },
    ),
    GoRoute(
      path: '/elder/:id/edit',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return ElderFormScreen(elderId: id);
      },
    ),
  ],
);

class ElderCareApp extends StatelessWidget {
  const ElderCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Elder Care',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.light,
        ),
        // High contrast for elderly
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          headlineLarge: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          bodyLarge: TextStyle(
            fontSize: 20,
            color: Colors.black87,
          ),
        ),
        // Large touch targets
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(88, 60),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
      ),
      routerConfig: router,
    );
  }
}
