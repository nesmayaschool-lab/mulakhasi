import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class OcrLanguage {
  final String code;
  final String name;
  final int approxMb;
  const OcrLanguage(this.code, this.name, this.approxMb);

  String get url =>
      'https://github.com/tesseract-ocr/tessdata_fast/raw/main/$code.traineddata';
}

const List<OcrLanguage> kOcrLanguages = [
  OcrLanguage('ara', 'العربية', 4),
  OcrLanguage('eng', 'English', 4),
  OcrLanguage('fra', 'Français', 4),
  OcrLanguage('spa', 'Español', 4),
  OcrLanguage('deu', 'Deutsch', 4),
  OcrLanguage('tur', 'Türkçe', 4),
  OcrLanguage('urd', 'اردو', 4),
  OcrLanguage('chi_sim', '中文 (简体)', 15),
  OcrLanguage('por', 'Português', 4),
  OcrLanguage('ind', 'Bahasa Indonesia', 4),
];

/// رموز محرك الصوت (BCP-47) لكل لغة
const Map<String, String> kTtsCodes = {
  'ara': 'ar',
  'eng': 'en-US',
  'fra': 'fr-FR',
  'spa': 'es-ES',
  'deu': 'de-DE',
  'tur': 'tr-TR',
  'urd': 'ur-PK',
  'chi_sim': 'zh-CN',
  'por': 'pt-BR',
  'ind': 'id-ID',
};

/// نص تجريبي للصوت بكل لغة
const Map<String, String> kSampleTexts = {
  'ara': 'مرحباً، هذا اختبار للصوت العربي.',
  'eng': 'Hello, this is a voice test.',
  'fra': 'Bonjour, ceci est un test vocal.',
  'spa': 'Hola, esta es una prueba de voz.',
  'deu': 'Hallo, das ist ein Sprachtest.',
  'tur': 'Merhaba, bu bir ses testidir.',
  'urd': 'خوش آمدید، یہ آواز کا تجربہ ہے۔',
  'chi_sim': '你好，这是语音测试。',
  'por': 'Olá, este é um teste de voz.',
  'ind': 'Halo, ini adalah tes suara.',
};

class LanguageManager {
  static Future<Directory> _dir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'tessdata'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<File> _fileFor(String code) async {
    final dir = await _dir();
    return File(p.join(dir.path, '$code.traineddata'));
  }

  static Future<bool> isInstalled(String code) async =>
      (await _fileFor(code)).exists();

  static Future<void> remove(String code) async {
    final f = await _fileFor(code);
    if (await f.exists()) await f.delete();
  }

  /// يعيد نسبة التقدّم من 0 إلى 1، ويرمي خطأً عند الفشل
  static Stream<double> download(OcrLanguage lang) {
    final controller = StreamController<double>();
    _runDownload(lang, controller);
    return controller.stream;
  }

  static Future<void> _runDownload(
      OcrLanguage lang, StreamController<double> out) async {
    final client = http.Client();
    final target = await _fileFor(lang.code);
    final part = File('${target.path}.part');
    try {
      final response = await client
          .send(http.Request('GET', Uri.parse(lang.url)))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final total = response.contentLength ?? 0;
      var received = 0;
      final sink = part.openWrite();
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) out.add(received / total);
      }
      await sink.close();
      if (received < 10000) {
        throw Exception('الملف المحمّل غير صالح');
      }
      if (await target.exists()) await target.delete();
      await part.rename(target.path);
      out.add(1);
    } catch (e) {
      if (await part.exists()) await part.delete();
      out.addError(e);
    } finally {
      client.close();
      await out.close();
    }
  }
}
