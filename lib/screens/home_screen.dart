import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/app_settings.dart';
import '../l10n/app_localizations.dart';
import '../widgets/mode_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ModeCard(
          icon: Icons.camera_alt,
          color: Colors.indigo,
          title: l.startNow,
          subtitle: l.modeCaptureDesc,
          onTap: () => context.push('/modes/capture'),
        ),
        const SizedBox(height: 12),
        ModeCard(
          icon: Icons.style,
          color: Colors.teal,
          title: l.modeReview,
          subtitle: l.modeReviewDesc,
          onTap: () => context.push('/modes/review'),
        ),
        if (!AppSettings.instance.isPro) ...[
          const SizedBox(height: 24),
          Center(
            child: TextButton(
              onPressed: () => context.go('/settings'),
              child: Text(l.proTitle),
            ),
          ),
        ],
      ]),
    );
  }
}
