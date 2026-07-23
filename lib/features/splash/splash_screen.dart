import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/neon_border_container.dart';
import '../../services/local_storage_service.dart';
import '../../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), _goNext);
  }

  void _goNext() {
    if (!mounted) {
      return;
    }
    final auth = context.read<AuthService>();
    if (!auth.isSignedIn) {
      context.goNamed('login');
      return;
    }
    final storage = context.read<LocalStorageService>();
    context.goNamed(storage.onboardingComplete ? 'home' : 'onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeonBorderContainer(
                  color: AppTheme.gold,
                  padding: const EdgeInsets.all(18),
                  child: const Icon(
                    Icons.architecture_rounded,
                    size: 58,
                    color: AppTheme.gold,
                  ),
                ).animate().scale(
                  begin: const Offset(0.72, 0.72),
                  duration: 700.ms,
                  curve: Curves.easeOutBack,
                ),
                const SizedBox(height: 24),
                Text(
                  AppConstants.appName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.18),
                const SizedBox(height: 10),
                Text(
                  'Blueprint mission loading...',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.cyan,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 28),
                ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: const LinearProgressIndicator(
                        minHeight: 7,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(AppTheme.gold),
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .shimmer(
                      duration: 1300.ms,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
