import 'package:go_router/go_router.dart';
import 'screens/connect_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/triage_screen.dart';
import 'screens/summary_screen.dart';
import 'models/cleanup_category.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const ConnectScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (_, __) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/triage',
      builder: (context, state) {
        final category = state.extra as CleanupCategory;
        return TriageScreen(category: category);
      },
    ),
    GoRoute(
      path: '/summary',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return SummaryScreen(
          trashIds: List<String>.from(extra['trashIds'] as List),
          kept: extra['kept'] as int,
          deleted: extra['deleted'] as int,
        );
      },
    ),
  ],
);
