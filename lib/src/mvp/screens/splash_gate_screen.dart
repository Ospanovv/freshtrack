import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../models/app_user_profile.dart';
import '../repositories/user_repository.dart';
import '../widgets/mvp_widgets.dart';
import 'business_onboarding_screen.dart';
import 'login_screen.dart';
import 'main_nav_screen.dart';

class SplashGateScreen extends StatefulWidget {
  const SplashGateScreen({super.key});

  @override
  State<SplashGateScreen> createState() => _SplashGateScreenState();
}

class _SplashGateScreenState extends State<SplashGateScreen> {
  bool _minimumSplashShown = false;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 900), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _minimumSplashShown = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();

    if (!_minimumSplashShown) {
      return const _SplashScreen();
    }

    if (user == null) {
      return const LoginScreen();
    }

    return StreamBuilder<AppUserProfile?>(
      stream: context.read<UserRepository>().watchProfile(user.uid),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<AppUserProfile?> profileSnapshot,
          ) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _SplashScreen();
            }

            if (profileSnapshot.hasError) {
              return Scaffold(
                body: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: StateView(
                        icon: Icons.error_outline_rounded,
                        title: 'Profile check failed',
                        message:
                            'Unable to load setup data. Please restart the app.',
                        action: ElevatedButton.icon(
                          onPressed: () => setState(() {}),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retry'),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            final AppUserProfile? profile = profileSnapshot.data;
            if (profile == null || !profile.onboardingCompleted) {
              return const BusinessOnboardingScreen();
            }

            return const MainNavScreen();
          },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.hero),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.auto_graph_rounded,
                  color: Colors.white,
                  size: 44,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'FreshTrack AI',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Smart operations for modern cafes',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
