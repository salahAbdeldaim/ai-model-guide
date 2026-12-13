import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/ai_model.dart';
import '../../models/model_query.dart';
import '../../providers/profile_provider.dart';
import '../../screens/explore_screen.dart';
import '../../screens/favorites_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/model_details_screen.dart';
import '../../screens/onboarding_screen.dart';
import '../../screens/profile_screen.dart';
import '../../widgets/app_shell.dart';

/// Application routes and the onboarding redirect guard.
///
/// Guard rule:
/// - No saved profile -> only `/onboarding` is allowed.
/// - Saved profile -> `/onboarding` redirects to `/home`.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref.listen(profileProvider, (previous, next) {
    refreshNotifier.value++;
  });
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final hasProfile = ref.read(profileProvider) != null;
      final isOnboarding = state.matchedLocation == '/onboarding';

      if (!hasProfile && !isOnboarding) return '/onboarding';
      if (hasProfile && isOnboarding) return '/home';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(location: state.uri.path, child: child);
        },
        routes: <RouteBase>[
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/explore',
            builder: (context, state) {
              final parameters = state.uri.queryParameters;
              final hasCategory =
                  parameters.containsKey('task') ||
                  parameters.containsKey('language');
              final initialQuery = hasCategory
                  ? ModelQuery(
                      task: parameters['task'],
                      language: parameters['language'],
                    )
                  : null;
              return ExploreScreen(
                // A new key makes a category tap replace old filter state.
                key: ValueKey<String>(state.uri.toString()),
                initialQuery: initialQuery,
                title: parameters['title'],
              );
            },
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/model/:id',
        builder: (context, state) {
          final extra = state.extra;
          return ModelDetailsScreen(
            modelId: state.pathParameters['id'] ?? '',
            model: extra is AiModel ? extra : null,
          );
        },
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
