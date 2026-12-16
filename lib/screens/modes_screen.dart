import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../widgets/mode_card.dart';

class ModesScreen extends StatelessWidget {
  const ModesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.navModes)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ModeCard(
          icon: Icons.camera_alt,
          color: Colors.indigo,
          title: l.modeCapture,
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
        const SizedBox(height: 12),
        ModeCard(
          icon: Icons.quiz,
          color: Colors.orange,
          title: l.modeQuiz,
          subtitle: l.modeQuizDesc,
        ),
      ]),
    );
  }
}
