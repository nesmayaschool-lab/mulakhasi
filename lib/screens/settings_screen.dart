import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/app_settings.dart';
import '../l10n/app_localizations.dart';
import '../services/pro_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final s = AppSettings.instance;

    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(l.navSettings)),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(l.settingsLanguage,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButton<String>(
            isExpanded: true,
            value: s.langPref,
            items: [
              DropdownMenuItem(value: 'auto', child: Text(l.languageAuto)),
              for (final e in kLanguageNames.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) {
              if (v != null) s.setLang(v);
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.translate),
            title: const Text('اللغات والأصوات'),
            subtitle: const Text('تحميل لغات التعرف الضوئي وتجربة الصوت'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/languages'),
          ),
          const Divider(height: 40),
          if (s.isPro)
            Text(l.proActive, style: const TextStyle(fontSize: 18))
          else ...[
            FilledButton(
              onPressed: () => ProService.buy(),
              child: Text(l.proBuy),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ProService.restore(),
              child: Text(l.proRestore),
            ),
          ],
        ]),
      ),
    );
  }
}
