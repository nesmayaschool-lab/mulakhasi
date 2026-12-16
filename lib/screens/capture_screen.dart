import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import '../core/illustrator.dart';
import '../core/language_detect.dart';
import '../core/qa_generator.dart';
import '../core/summarizer.dart';
import '../data/study_db.dart';
import '../l10n/app_localizations.dart';
import '../services/ads.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  bool _busy = false;
  List<QA> _result = [];

  Future<void> _capture() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.camera, imageQuality: 90);
    if (file == null) return;

    setState(() => _busy = true);
    final res = await OcrService.run(file.path);
    final top = Summarizer.topSentences(res.text, count: 6);
    final qas = QAGenerator.generate(top);
    if (qas.isNotEmpty) {
      await StudyDb.saveCards(
        '${DateTime.now().toString().substring(0, 16)} [${res.lang}]',
        res.lang,
        qas,
      );
      Ads.onActionCompleted();
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = qas;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.modeCapture)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _capture,
        icon: const Icon(Icons.camera_alt),
        label: Text(l.startNow),
      ),
      body: _busy
          ? const Center(child: CircularProgressIndicator())
          : _result.isEmpty
              ? Center(child: Text(l.modeCaptureDesc, textAlign: TextAlign.center))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final qa in _result) ...[
                      Text(qa.question,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      SvgPicture.string(Illustrator.build(qa)),
                      const SizedBox(height: 8),
                      Text('${l.answerLabel} ${qa.answer}'),
                      const Divider(height: 32),
                    ],
                  ],
                ),
    );
  }
}
