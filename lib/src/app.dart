import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'mvp/repositories/forecast_repository.dart';
import 'mvp/repositories/inventory_repository.dart';
import 'mvp/repositories/order_repository.dart';
import 'mvp/repositories/user_repository.dart';
import 'mvp/screens/splash_gate_screen.dart';
import 'mvp/services/auth_service.dart';
import 'theme/app_theme.dart';

class FreshTrackApp extends StatelessWidget {
  const FreshTrackApp({super.key, this.initializationError});

  final String? initializationError;

  @override
  Widget build(BuildContext context) {
    if (initializationError != null) {
      return MaterialApp(
        title: 'FreshTrack AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: _FirebaseConfigErrorScreen(message: initializationError!),
      );
    }

    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(
            googleClientId: AppConfig.googleClientIdOrNull,
            googleServerClientId: AppConfig.googleServerClientIdOrNull,
          ),
        ),
        Provider<UserRepository>(create: (_) => UserRepository()),
        Provider<InventoryRepository>(create: (_) => InventoryRepository()),
        Provider<ForecastRepository>(create: (_) => ForecastRepository()),
        Provider<OrderRepository>(create: (_) => OrderRepository()),
        StreamProvider<User?>(
          create: (BuildContext context) =>
              context.read<AuthService>().authStateChanges,
          initialData: null,
        ),
      ],
      child: MaterialApp(
        title: 'FreshTrack AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashGateScreen(),
      ),
    );
  }
}

class _FirebaseConfigErrorScreen extends StatelessWidget {
  const _FirebaseConfigErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.settings_suggest_outlined,
                  size: 42,
                  color: AppPalette.accentOrange,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Firebase configuration is required',
                  style: Theme.of(context).textTheme.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Run `flutterfire configure` and replace firebase options.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
