import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/appointment/presentation/screens/appointment_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/reminders/presentation/screens/reminders_screen.dart';
import 'features/import/presentation/screens/import_screen.dart';
import 'dart:io';

void main() {
  // Global error handling setup
  ErrorWidget.builder = (FlutterErrorDetails details) {
    stderr.writeln('FLUTTER ERROR: ${details.exceptionAsString()}');
    stderr.writeln(details.stack?.toString() ?? '');
    return Scaffold(
      body: Center(child: Text('Error: ${details.exception}')),
    );
  };

  runApp(const VaccinRappelApp());
}

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/appointments',
      builder: (context, state) => const AppointmentScreen(),
    ),
    GoRoute(
      path: '/reminders',
      builder: (context, state) => const RemindersScreen(),
    ),
    GoRoute(
      path: '/import',
      builder: (context, state) => const ImportScreen(),
    ),
  ],
);

class VaccinRappelApp extends StatelessWidget {
  const VaccinRappelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'VaccinRappel',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,
      routerConfig: _router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr', ''), // French
        Locale('ee', ''), // Éwé
        Locale('kab', ''), // Kabyè
      ],
    );
  }
}
