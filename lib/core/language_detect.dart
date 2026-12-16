import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import 'app_settings.dart';

class LangDetect {
  static const _stop = {
    'en': ['the', 'and', 'of', 'is', 'to', 'in', 'that', 'with'],
    'fr': ['le', 'la', 'et', 'les', 'des', 'est', 'une', 'que'],
    'es': ['el', 'los', 'las', 'y', 'es', 'una', 'del', 'por'],
    'de': ['der', 'die', 'und', 'ist', 'das', 'nicht', 'mit', 'ein'],
    'tr': ['ve', 'bir', 'bu', 'için', 'ile', 'olan', 'daha', 'çok'],
    'pt': ['não', 'uma', 'para', 'com', 'são', 'você', 'também', 'mais'],
    'id': ['yang', 'dan', 'itu', 'dengan', 'untuk', 'tidak', 'ini', 'adalah'],
    'ar': ['في', 'من', 'على', 'إلى', 'هذا', 'التي', 'أن', 'مع'],
  };

  static final _cjk = RegExp(r'[\u4e00-\u9fff]');
  static final _arabic = RegExp(r'[\u0600-\u06FF]');
  static final _urduOnly = RegExp('[ٹڈڑںےھۓ]');

  static String detect(String text) {
    final letters = RegExp(r'\p{L}', unicode: true).allMatches(text).length;
    if (letters > 0 && _cjk.allMatches(text).length / letters > 0.3) {
      return 'zh';
    }

    final words = RegExp(r'\p{L}+', unicode: true)
        .allMatches(text.toLowerCase())
        .map((m) => m.group(0)!)
        .toList();
    if (words.isEmpty) return 'en';

    final arabicWords = words.where(_arabic.hasMatch).length;
    if (arabicWords / words.length > 0.5) {
      return _urduOnly.hasMatch(text) ? 'ur' : 'ar';
    }

    var best = 'en';
    var bestScore = 0;
    _stop.forEach((lang, list) {
      final score = words.where(list.contains).length;
      if (score > bestScore) {
        best = lang;
        bestScore = score;
      }
    });
    return best;
  }

  /// حزم Tesseract المطلوبة لكل لغة
  static String ocrPacks(String lang) => const {
        'ar': 'ara+eng',
        'en': 'eng',
        'fr': 'fra+eng',
        'es': 'spa+eng',
        'de': 'deu+eng',
        'tr': 'tur+eng',
        'ur': 'urd+ara',
        'zh': 'chi_sim+eng',
        'pt': 'por+eng',
        'id': 'ind+eng',
      }[lang] ??
      'eng';
}

class OcrService {
  /// يعيد النص واللغة. في الوضع التلقائي يعيد التعرف بالحزمة الصحيحة إذا اختلفت اللغة.
  static Future<({String text, String lang})> run(String imagePath) async {
    final pref = AppSettings.instance.langPref;
    var lang = pref == 'auto' ? 'ar' : pref;
    var text = await _ocr(imagePath, LangDetect.ocrPacks(lang));

    if (pref == 'auto') {
      final detected = LangDetect.detect(text);
      if (detected != lang) {
        lang = detected;
        text = await _ocr(imagePath, LangDetect.ocrPacks(lang));
      }
    }
    return (text: text, lang: lang);
  }

  static Future<String> _ocr(String path, String packs) =>
      FlutterTesseractOcr.extractText(
        path,
        language: packs,
        args: {'psm': '6', 'preserve_interword_spaces': '1'},
      );
}
