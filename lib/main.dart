import 'package:flutter/material.dart';
import 'app/router.dart';
import 'core/app_settings.dart';
import 'l10n/app_localizations.dart';
import 'services/ads.dart';
import 'services/pro_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  await Ads.init();
  await ProService.init();
  runApp(const StudyApp());
}

class StudyApp extends StatelessWidget {
  const StudyApp({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppSettings.instance,
        builder: (context, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
          routerConfig: router,
          locale: AppSettings.instance.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          localeResolutionCallback: (device, supported) {
            for (final s in supported) {
              if (device != null && s.languageCode == device.languageCode) {
                return s;
              }
            }
            return const Locale('en');
          },
        ),
      );
}
