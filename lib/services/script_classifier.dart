/// تصنيف النص حسب عائلة الكتابة الغالبة فيه.
/// يُستعمل لتحديد المحرك المناسب لكل سطر في الصفحة المختلطة.
enum ScriptFamily { arabic, latin, cjk, devanagari, unknown }

bool _isArabic(int r) =>
    (r >= 0x0600 && r <= 0x06FF) ||
    (r >= 0x0750 && r <= 0x077F) ||
    (r >= 0x08A0 && r <= 0x08FF) ||
    (r >= 0xFB50 && r <= 0xFDFF) ||
    (r >= 0xFE70 && r <= 0xFEFF);

bool _isLatin(int r) =>
    (r >= 0x41 && r <= 0x5A) ||
    (r >= 0x61 && r <= 0x7A) ||
    (r >= 0xC0 && r <= 0x24F && r != 0xD7 && r != 0xF7);

bool _isCjk(int r) =>
    (r >= 0x4E00 && r <= 0x9FFF) ||
    (r >= 0x3040 && r <= 0x30FF) ||
    (r >= 0xAC00 && r <= 0xD7AF);

bool _isDevanagari(int r) => r >= 0x0900 && r <= 0x097F;

/// يحسب عدد الحروف في كل عائلة ويعيد العائلة الأكثر حضوراً.
ScriptFamily classifyText(String text) {
  var arabic = 0, latin = 0, cjk = 0, deva = 0;
  for (final r in text.runes) {
    if (_isArabic(r)) {
      arabic++;
    } else if (_isLatin(r)) {
      latin++;
    } else if (_isCjk(r)) {
      cjk++;
    } else if (_isDevanagari(r)) {
      deva++;
    }
  }
  final best = [arabic, latin, cjk, deva].reduce((a, b) => a > b ? a : b);
  if (best == 0) return ScriptFamily.unknown;
  if (arabic == best) return ScriptFamily.arabic;
  if (latin == best) return ScriptFamily.latin;
  if (cjk == best) return ScriptFamily.cjk;
  return ScriptFamily.devanagari;
}

/// يعيد نسبة الحروف العربية من مجموع الحروف المعروفة في النص (بين 0 و 1).
double arabicRatio(String text) {
  var arabic = 0, known = 0;
  for (final r in text.runes) {
    if (_isArabic(r)) {
      arabic++;
      known++;
    } else if (_isLatin(r) || _isCjk(r) || _isDevanagari(r)) {
      known++;
    }
  }
  return known == 0 ? 0 : arabic / known;
}
