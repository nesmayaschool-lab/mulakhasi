import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:image_picker/image_picker.dart';
import 'compare_screen.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// شاشة اختبار القراءة: تعرض النص الخام كما يقرؤه المحرك الأصلي
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  String? _imagePath;
  String _text = '';
  String _info = 'صوّر صفحة أو اختر صورة لتبدأ';
  bool _busy = false;
  double _fontSize = 18;
  String _lang = 'ara';

  static const Map<String, String> _langs = {
    'auto': 'تلقائي (اكتشاف اللغة)',
    'ara': 'العربية',
    'eng': 'English',
    'fra': 'Français',
    'spa': 'Español',
    'deu': 'Deutsch',
    'tur': 'Türkçe',
    'por': 'Português',
    'ind': 'Bahasa Indonesia',
    'urd': 'اردو',
  };

  Future<void> _pick(ImageSource src) async {
    final f = await ImagePicker().pickImage(source: src, imageQuality: 100);
    if (f == null) return;
    setState(() {
      _imagePath = f.path;
      _busy = true;
      _text = '';
      _info = 'جارٍ القراءة...';
    });
    try {
      final text = await _read(await _prepare(f.path));
      setState(() {
        _text = text;
        _info = text.trim().isEmpty ? 'لم يُقرأ أي نص' : 'تمت القراءة (${text.length} حرفاً)';
      });
    } catch (e) {
      setState(() => _info = 'حدث خطأ: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// تحويل الصورة إلى أبيض وأسود مع رفع التباين، وتصغيرها إن كانت كبيرة لتسريع القراءة
  Future<String> _prepare(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return path;
      var out = img.grayscale(decoded);
      out = img.adjustColor(out, contrast: 1.4);
      if (out.width > 2000) out = img.copyResize(out, width: 2000);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/prepared_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(img.encodeJpg(out, quality: 92));
      return file.path;
    } catch (_) {
      return path;
    }
  }

  /// في الوضع التلقائي نقرأ بالعربية أولاً، فإن كان النص لاتينياً نعيد القراءة بالإنجليزية
  Future<String> _read(String path) async {
    if (_lang != 'auto') return _ocr(path, _lang);
    final first = await _ocr(path, 'ara');
    if (_isLatin(first)) return _ocr(path, 'eng');
    return first;
  }

  Future<String> _ocr(String path, String pack) => TesseractOcr.extractText(
        path,
        config: OCRConfig(
          language: pack,
          engine: OCREngine.tesseract,
          options: {'preserve_interword_spaces': '1', 'tessedit_pageseg_mode': '6'},
        ),
      );

  bool _isLatin(String t) {
    final ar = RegExp(r'[\u0600-\u06FF]').allMatches(t).length;
    final la = RegExp(r'[A-Za-z]').allMatches(t).length;
    return la > ar;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قراءة الصفحة (اختبار)'),
        actions: [
          IconButton(
            tooltip: 'مقارنة المحركين',
            icon: const Icon(Icons.compare),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CompareScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          DropdownButton<String>(
            isExpanded: true,
            value: _lang,
            items: [
              for (final e in _langs.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _lang = v);
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('صوّر'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text('اختر صورة'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_info),
          if (_busy) const LinearProgressIndicator(),
          if (_imagePath != null) ...[
            const SizedBox(height: 8),
            const Text('اضغط الصورة بإصبعين للتكبير', style: TextStyle(color: Colors.grey)),
            SizedBox(
              height: 320,
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Image.file(File(_imagePath!), fit: BoxFit.contain),
              ),
            ),
          ],
          Row(
            children: [
              const Text('حجم الخط'),
              IconButton(
                tooltip: 'تصغير',
                onPressed: () => setState(() => _fontSize = (_fontSize - 2).clamp(12.0, 32.0).toDouble()),
                icon: const Icon(Icons.remove),
              ),
              IconButton(
                tooltip: 'تكبير',
                onPressed: () => setState(() => _fontSize = (_fontSize + 2).clamp(12.0, 32.0).toDouble()),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const Divider(),
          SelectableText(
            _text,
            style: TextStyle(fontSize: _fontSize, height: 2.0, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }
}
