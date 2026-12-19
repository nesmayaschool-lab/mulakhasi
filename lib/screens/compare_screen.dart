import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';

import '../services/script_classifier.dart';

/// شاشة المقارنة: تقرأ الصورة نفسها بالمحركين وتعرض النتيجتين سطراً سطراً.
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _LineRow {
  final String text;
  final ScriptFamily family;
  final double arabicShare;
  final String suggested;

  _LineRow(this.text, this.family, this.arabicShare, this.suggested);
}

String _familyName(ScriptFamily f) {
  switch (f) {
    case ScriptFamily.arabic:
      return 'عربي';
    case ScriptFamily.latin:
      return 'لاتيني';
    case ScriptFamily.cjk:
      return 'صيني/ياباني/كوري';
    case ScriptFamily.devanagari:
      return 'ديفاناغاري';
    case ScriptFamily.unknown:
      return 'غير معروف';
  }
}

_LineRow _row(String text) {
  final family = classifyText(text);
  final share = arabicRatio(text);
  final suggested = family == ScriptFamily.arabic
      ? 'Tesseract'
      : family == ScriptFamily.latin
          ? 'ML Kit'
          : 'غير محدد';
  return _LineRow(text, family, share, suggested);
}

class _CompareScreenState extends State<CompareScreen> {
  bool _busy = false;
  String _status = 'صوّر صفحة أو اختر صورة للمقارنة';
  List<_LineRow> _tess = [];
  List<_LineRow> _mlkit = [];

  Future<void> _run(ImageSource src) async {
    final f = await ImagePicker().pickImage(source: src, imageQuality: 100);
    if (f == null) return;
    setState(() {
      _busy = true;
      _status = 'جارٍ القراءة بالمحركين...';
      _tess = [];
      _mlkit = [];
    });
    try {
      final tessText = await TesseractOcr.extractText(
        f.path,
        config: OCRConfig(
          language: 'ara',
          engine: OCREngine.tesseract,
          options: {'preserve_interword_spaces': '1', 'tessedit_pageseg_mode': '6'},
        ),
      );

      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final mlLines = <String>[];
      try {
        final result = await recognizer.processImage(InputImage.fromFilePath(f.path));
        for (final block in result.blocks) {
          for (final line in block.lines) {
            mlLines.add(line.text);
          }
        }
      } finally {
        await recognizer.close();
      }

      final tessRows = tessText
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .map(_row)
          .toList();
      final mlRows = mlLines
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .map(_row)
          .toList();

      setState(() {
        _tess = tessRows;
        _mlkit = mlRows;
        _status = 'أسطر Tesseract: ${tessRows.length}   |   أسطر ML Kit: ${mlRows.length}';
      });
    } catch (e) {
      setState(() => _status = 'حدث خطأ: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _section(String title, List<_LineRow> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Divider(),
        if (rows.isEmpty) const Text('لا توجد أسطر'),
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(r.text, style: const TextStyle(fontSize: 17, height: 1.8)),
                Text(
                  'العائلة: ${_familyName(r.family)}  |  حروف عربية: ${(r.arabicShare * 100).round()}%  |  المقترح: ${r.suggested}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مقارنة المحركين')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _run(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('صوّر'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text('اختر صورة'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_status),
          if (_busy) const LinearProgressIndicator(),
          _section('Tesseract (العربي)', _tess),
          _section('ML Kit (اللاتيني)', _mlkit),
        ],
      ),
    );
  }
}
