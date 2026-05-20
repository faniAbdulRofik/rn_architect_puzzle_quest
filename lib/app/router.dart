import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/game_difficulty.dart';
import '../features/about/about_screen.dart';
import '../features/collection/collection_screen.dart';
import '../features/difficulty/difficulty_screen.dart';
import '../features/game/game_screen.dart';
import '../features/home/home_screen.dart';
import '../features/leaderboard/leaderboard_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/puzzle_selection/puzzle_selection_screen.dart';
import '../features/result/result_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';
import '../models/game_result_model.dart';
import '../models/game_session_args.dart';

class AppRouter {
  const AppRouter._();

  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          name: 'onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/difficulty',
          name: 'difficulty',
          builder: (context, state) => const DifficultyScreen(),
        ),
        GoRoute(
          path: '/puzzles/:difficulty',
          name: 'puzzleSelection',
          builder: (context, state) {
            final difficulty = difficultyFromId(
              state.pathParameters['difficulty'] ?? 'easy',
            );
            return PuzzleSelectionScreen(difficulty: difficulty);
          },
        ),
        GoRoute(
          path: '/game',
          name: 'game',
          builder: (context, state) {
            final args = state.extra;
            if (args is GameSessionArgs) {
              return GameScreen(args: args);
            }
            return const DifficultyScreen();
          },
        ),
        GoRoute(
          path: '/result',
          name: 'result',
          builder: (context, state) {
            final result = state.extra;
            if (result is GameResultModel) {
              return ResultScreen(result: result);
            }
            return const HomeScreen();
          },
        ),
        GoRoute(
          path: '/leaderboard',
          name: 'leaderboard',
          builder: (context, state) => const LeaderboardScreen(),
        ),
        GoRoute(
          path: '/collection',
          name: 'collection',
          builder: (context, state) => const CollectionScreen(),
        ),
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/about',
          name: 'about',
          builder: (context, state) => const AboutScreen(),
        ),
      ],
      errorBuilder: (context, state) =>
          Scaffold(body: Center(child: Text('Route not found: ${state.uri}'))),
    );
  }
}
