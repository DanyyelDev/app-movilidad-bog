import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/data/app_state.dart';
import '../features/anden/anden_screens.dart';
import '../features/avatar/avatar_creator_screen.dart';
import '../features/community/community_screens.dart';
import '../features/compare/compare_home.dart';
import '../features/compare/impact_screen.dart';
import '../features/compare/map_screen.dart';
import '../features/compare/report_screen.dart';
import '../features/compare/results_screens.dart';
import '../features/compare/search_screen.dart';
import '../features/compare/trip_screens.dart';
import '../features/news/news_screens.dart';
import '../features/onboarding/onboarding_screens.dart';
import '../features/profile/profile_screens.dart';
import '../features/prudencia/prudencia_screen.dart';
import '../features/settings/settings_screens.dart';
import '../features/vehicles/vehicles_screens.dart';
import 'shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildRouter(AppState state) {
  GoRoute full(String path, Widget Function(GoRouterState s) b) =>
      GoRoute(path: path, parentNavigatorKey: rootNavigatorKey, builder: (_, s) => b(s));

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    // Enlaces profundos del QR de El Andén: callejero://anden/exp/<id>.
    redirect: (context, s) {
      final u = s.uri;
      if (u.host == 'anden') return '/anden${u.path == '/' ? '' : u.path}';
      if (u.path.startsWith('/exp/')) return '/anden${u.path}';
      return null;
    },
    routes: [
      full('/splash', (_) => const SplashScreen()),
      full('/welcome', (_) => const WelcomeScreen()),
      full('/auth/method', (_) => const AuthMethodScreen()),
      full('/auth/email', (_) => const AuthEmailScreen()),
      full('/auth/password', (_) => const AuthPasswordScreen()),
      full('/signup/alias', (_) => const SignupAliasScreen()),
      full('/signup/locality', (_) => const SignupLocalityScreen()),
      full('/signup/modes', (_) => const SignupModesScreen()),
      full('/signup/archetype', (_) => const SignupArchetypeScreen()),
      full('/signup/consent', (_) => const SignupConsentScreen()),
      full('/signup/permissions', (_) => const SignupPermissionsScreen()),
      full('/signup/done', (_) => const SignupDoneScreen()),
      full('/avatar/create', (s) => AvatarCreatorScreen(fromSignup: s.uri.queryParameters['signup'] == '1')),
      full('/anden', (_) => const AndenHomeScreen()),
      full('/anden/scan', (_) => const AndenScanScreen()),
      full('/anden/exp/:qrId', (s) => AndenExperienceScreen(qrId: s.pathParameters['qrId']!)),
      full('/anden/commitment', (_) => const AndenCommitmentScreen()),
      full('/settings', (_) => const SettingsScreen()),
      full('/settings/appearance', (_) => const AppearanceSettingsScreen()),
      full('/settings/privacy', (_) => const PrivacySettingsScreen()),
      full('/settings/notifications', (_) => const NotificationSettingsScreen()),
      full('/settings/data', (_) => const DataSettingsScreen()),
      full('/compare/trip/:tripId', (s) => TripScreen(tripId: s.pathParameters['tripId']!)),
      full('/compare/trip/:tripId/done', (s) => TripDoneScreen(tripId: s.pathParameters['tripId']!)),
      StatefulShellRoute.indexedStack(
        builder: (context, s, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/compare',
              builder: (_, __) => const CompareHomeScreen(),
              routes: [
                GoRoute(path: 'search', builder: (_, __) => const SearchScreen()),
                GoRoute(
                  path: 'results',
                  builder: (_, __) => const ResultsScreen(),
                  routes: [GoRoute(path: ':optionId', builder: (_, s) => OptionDetailScreen(optionId: s.pathParameters['optionId']!))],
                ),
                GoRoute(path: 'map', builder: (_, s) => MapScreen(initialLayer: s.uri.queryParameters['layer'])),
                GoRoute(path: 'impact', builder: (_, __) => const ImpactScreen()),
                GoRoute(
                  path: 'vehicles',
                  builder: (_, __) => const VehiclesScreen(),
                  routes: [GoRoute(path: 'compare', builder: (_, s) => VehicleCompareScreen(ids: (s.uri.queryParameters['ids'] ?? '').split(',')))],
                ),
                GoRoute(path: 'report', builder: (_, __) => const ReportScreen()),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/news',
              builder: (_, __) => const NewsScreen(),
              routes: [GoRoute(path: ':articleId', builder: (_, s) => ArticleScreen(articleId: s.pathParameters['articleId']!))],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/community',
              builder: (_, __) => const CommunityScreen(),
              routes: [
                GoRoute(path: 'post/:id', builder: (_, s) => CommunityPostScreen(id: s.pathParameters['id']!)),
                GoRoute(path: 'new', builder: (_, s) => PublishScreen(fromTrip: s.uri.queryParameters['trip'])),
                GoRoute(path: 'groups', builder: (_, __) => const GroupsScreen()),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/prudencia', builder: (_, __) => const PrudenciaScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              builder: (_, __) => const ProfileScreen(),
              routes: [
                GoRoute(path: 'memory', builder: (_, __) => const MemoryScreen()),
                GoRoute(path: 'collection', builder: (_, __) => const CollectionScreen()),
                GoRoute(path: 'saved', builder: (_, __) => const SavedScreen()),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
}
