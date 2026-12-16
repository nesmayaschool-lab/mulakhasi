class ArabicText {
  static final _tashkeel = RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670]');

  static const _rawStop = [
    'في', 'من', 'على', 'إلى', 'عن', 'أن', 'إن', 'التي', 'الذي', 'هذا',
    'هذه', 'مع', 'كان', 'كانت', 'أو', 'ثم', 'قد', 'لا', 'ما', 'هو',
    'هي', 'كل', 'بين', 'عند', 'لكن', 'حيث', 'كما',
  ];

  static final Set<String> _stop = _rawStop.map(normalize).toSet();

  static const _zhStop = {'的是', '了我', '在一', '和的', '一个', '这个', '那个', '我们'};

  /// تطبيع للمقارنة فقط (لا يُعرض للمستخدم)
  static String normalize(String s) => s
      .replaceAll(_tashkeel, '')
      .replaceAll(RegExp('[إأآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي');

  static bool isCjk(String s) => RegExp(r'[\u4e00-\u9fff]').hasMatch(s);

  static List<String> sentences(String text) => text
      .split(RegExp(r'[.؟?!\n。！？；]+'))
      .map((e) => e.trim())
      .where((e) => e.length > 12 || (isCjk(e) && e.length > 4))
      .toList();

  /// كلمات مفتاحية مطبّعة، أو ثنائيات حروف للصينية
  static List<String> words(String sentence) {
    if (isCjk(sentence)) {
      final chars = sentence.replaceAll(
          RegExp(r'[\s，。！？、；：“”‘’（）()《》,.!?;:]'), '');
      final out = <String>[];
      for (var i = 0; i + 1 < chars.length; i++) {
        final g = chars.substring(i, i + 2);
        if (!_zhStop.contains(g)) out.add(g);
      }
      return out;
    }
    return normalize(sentence)
        .split(RegExp(r'[\s،,;:()\[\]"«»]+'))
        .where((w) => w.length > 2 && !_stop.contains(w))
        .toList();
  }

  /// تنظيف الكلمة من علامات الترقيم مع الحفاظ على شكلها الأصلي
  static String clean(String p) =>
      p.replaceAll(RegExp(r'[^\u0621-\u064A\u0660-\u0669A-Za-z0-9\u4e00-\u9fff]'), '');
}
