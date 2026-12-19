/// تقسيم الصفحة إلى شرائط أفقية بين أسطر ML Kit اللاتينية،
/// ثم ترتيب نتائج المحركين حسب موضع كل جزء من الصفحة.
///
/// ملاحظة: مكتبة tesseract_ocr تعيد نصاً فقط دون مواضع الكلمات،
/// لذلك نحدد موقع كل نتيجة عربية من موقع الشريط الذي قُرئت منه.
library;

/// مستطيل أفقي يمثل سطراً مقروءاً بالحروف اللاتينية.
class Box {
  final int top;
  final int bottom;
  const Box(this.top, this.bottom);
}

/// شريط من الصفحة بين سطرين لاتينيين، يُقرأ بمحرك Tesseract العربي.
class Band {
  final int top;
  final int bottom;
  const Band(this.top, this.bottom);
}

/// جزء نهائي من الصفحة بعد القراءة، مع موضعه العمودي للترتيب.
class Segment {
  final int top;
  final bool latin;
  final String text;
  const Segment(this.top, this.latin, this.text);
}

/// يعيد الشرائط الواقعة بين أسطر المربعات اللاتينية، وتُهمل الشرائط الأقصر من [minHeight]
/// لأنها غالباً فراغات بين الأسطر لا تحتوي نصاً.
List<Band> arabicBands(List<Box> latin, int imageHeight, {int minHeight = 24}) {
  final sorted = [...latin]..sort((a, b) => a.top.compareTo(b.top));
  final bands = <Band>[];
  var cursor = 0;
  for (final b in sorted) {
    if (b.top - cursor >= minHeight) {
      bands.add(Band(cursor, b.top));
    }
    if (b.bottom > cursor) cursor = b.bottom;
  }
  if (imageHeight - cursor >= minHeight) {
    bands.add(Band(cursor, imageHeight));
  }
  return bands;
}

/// يرتب الأجزاء من أعلى الصفحة إلى أسفلها، فيبقى النص المختلط في ترتيبه الأصلي.
List<Segment> mergeSegments(List<Segment> items) {
  final sorted = [...items]..sort((a, b) => a.top.compareTo(b.top));
  return sorted;
}
