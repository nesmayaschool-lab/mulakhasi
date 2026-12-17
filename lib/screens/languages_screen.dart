import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/language_manager.dart';

class LanguagesScreen extends StatefulWidget {
  const LanguagesScreen({super.key});

  @override
  State<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends State<LanguagesScreen> {
  final Map<String, bool> _installed = {};
  final Map<String, double> _progress = {};
  final Map<String, String> _errors = {};
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _refresh() async {
    for (final l in kOcrLanguages) {
      _installed[l.code] = await LanguageManager.isInstalled(l.code);
    }
    if (mounted) setState(() {});
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<bool> _confirmMobileData() async {
    final net = await Connectivity().checkConnectivity();
    final onWifi = net.contains(ConnectivityResult.wifi) ||
        net.contains(ConnectivityResult.ethernet);
    if (onWifi) return true;
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تحميل عبر بيانات الجوال؟'),
        content: const Text(
            'أنت لست على الواي فاي. التحميل قد يستهلك جزءاً من باقتك.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _download(OcrLanguage l) async {
    if (!await _confirmMobileData()) return;
    setState(() {
      _progress[l.code] = 0;
      _errors.remove(l.code);
    });
    LanguageManager.download(l).listen(
      (value) {
        if (mounted) setState(() => _progress[l.code] = value);
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _progress.remove(l.code);
          _errors[l.code] = 'فشل التحميل، تحقق من الاتصال وأعد المحاولة.';
        });
      },
      onDone: () async {
        final ok = await LanguageManager.isInstalled(l.code);
        if (!mounted) return;
        setState(() {
          _progress.remove(l.code);
          _installed[l.code] = ok;
        });
      },
    );
  }

  Future<void> _delete(OcrLanguage l) async {
    await LanguageManager.remove(l.code);
    if (mounted) setState(() => _installed[l.code] = false);
  }

  Future<void> _testVoice(OcrLanguage l) async {
    final code = kTtsCodes[l.code];
    final sample = kSampleTexts[l.code];
    if (code == null || sample == null) return;
    final available = await _tts.isLanguageAvailable(code);
    if (!(available == true || available == 1)) {
      _snack('الصوت غير متوفر لهذه اللغة على جهازك. '
          'يمكنك تثبيت حزمة الصوت من إعدادات الجهاز.');
      return;
    }
    await _tts.setLanguage(code);
    await _tts.speak(sample);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اللغات والأصوات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'حمّل اللغات التي تحتاجها، وتُحفظ على جهازك لتعمل بدون إنترنت. '
                'يُفضَّل الواي فاي، لأن حجم كل لغة تقريباً من 4 إلى 15 ميغابايت.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final l in kOcrLanguages) _tile(l),
        ],
      ),
    );
  }

  Widget _tile(OcrLanguage l) {
    final installed = _installed[l.code] ?? false;
    final progress = _progress[l.code];
    final error = _errors[l.code];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l.name,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                Text('~${l.approxMb} MB',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 4),
            if (progress != null) ...[
              LinearProgressIndicator(value: progress > 0 ? progress : null),
              const SizedBox(height: 4),
              Text('جارٍ التحميل ${(progress * 100).round()}%'),
            ] else
              Text(installed ? 'محمّلة ✓' : 'غير محمّلة'),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(error, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (progress == null && !installed)
                  FilledButton.icon(
                    onPressed: () => _download(l),
                    icon: const Icon(Icons.download),
                    label: const Text('تحميل'),
                  ),
                if (progress == null && installed)
                  OutlinedButton.icon(
                    onPressed: () => _delete(l),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('حذف'),
                  ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'تجربة الصوت',
                  onPressed: () => _testVoice(l),
                  icon: const Icon(Icons.volume_up),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
