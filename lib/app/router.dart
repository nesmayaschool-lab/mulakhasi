import 'package:go_router/go_router.dart';
import 'main_shell.dart';
import '../screens/capture_screen.dart';
import '../screens/home_screen.dart';
import '../screens/languages_screen.dart';
import '../screens/modes_screen.dart';
import '../screens/review_screen.dart';
import '../screens/settings_screen.dart';

final router = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/modes', builder: (_, __) => const ModesScreen()),
        GoRoute(path: '/modes/capture', builder: (_, __) => const CaptureScreen()),
        GoRoute(path: '/modes/review', builder: (_, __) => const ReviewScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        GoRoute(
            path: '/settings/languages',
            builder: (_, __) => const LanguagesScreen()),
      ],
    ),
  ],
);
