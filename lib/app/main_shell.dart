import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/app_settings.dart';
import '../l10n/app_localizations.dart';
import '../services/ads.dart';
import '../services/offline_gate.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _tabs = ['/home', '/modes', '/settings'];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final path = GoRouterState.of(context).uri.path;
    final index = max(0, _tabs.indexWhere((t) => path.startsWith(t)));

    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) => Scaffold(
        body: OfflineGate(child: child),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!AppSettings.instance.isPro) const AdBanner(),
            NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (i) => context.go(_tabs[i]),
              destinations: [
                NavigationDestination(icon: const Icon(Icons.home), label: l.navHome),
                NavigationDestination(icon: const Icon(Icons.apps), label: l.navModes),
                NavigationDestination(icon: const Icon(Icons.settings), label: l.navSettings),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
