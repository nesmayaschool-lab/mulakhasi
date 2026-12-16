import 'arabic_text.dart';

class QA {
  final String question;
  final String answer;
  final String keyword;
  const QA(this.question, this.answer, this.keyword);
}

class QAGenerator {
  static final _definition =
      RegExp(r'^(.{2,40}?)\s+(هو|هي|يعني|تعني|هما|هم)\s+(.{5,})$');

  static List<QA> generate(List<String> sentences) {
    final freq = <String, int>{};
    for (final s in sentences) {
      for (final w in ArabicText.words(s)) {
        freq[w] = (freq[w] ?? 0) + 1;
      }
    }

    final out = <QA>[];
    for (final s in sentences) {
      // الصينية: ملء الفراغ بأكثر ثنائية تكراراً
      if (ArabicText.isCjk(s)) {
        final grams = ArabicText.words(s).toSet().toList();
        if (grams.isEmpty) continue;
        grams.sort((a, b) => (freq[b] ?? 0).compareTo(freq[a] ?? 0));
        final kw = grams.first;
        if (!s.contains(kw)) continue;
        out.add(QA('أكمل الفراغ: ${s.replaceFirst(kw, '_____')}', kw, kw));
        continue;
      }

      // 1) سؤال تعريف
      final m = _definition.firstMatch(s);
      if (m != null) {
        final verb = m.group(2)!;
        final term = m.group(1)!.trim();
        final question = (verb == 'يعني' || verb == 'تعني')
            ? 'ما معنى $term؟'
            : 'ما ${verb == 'هي' ? 'هي' : 'هو'} $term؟';
        out.add(QA(question, m.group(3)!.trim(), term));
        continue;
      }

      // 2) ملء الفراغ بأكثر كلمة مفتاحية تكراراً
      final words = ArabicText.words(s);
      if (words.isEmpty) continue;
      words.sort((a, b) => (freq[b] ?? 0).compareTo(freq[a] ?? 0));
      final kw = words.first;

      final parts = s.split(' ');
      final idx = parts.indexWhere(
          (p) => ArabicText.normalize(ArabicText.clean(p)) == kw);
      if (idx == -1) continue;

      final answer = ArabicText.clean(parts[idx]);
      final blanked = [...parts]..[idx] = '_____';
      out.add(QA('أكمل الفراغ: ${blanked.join(' ')}', answer, answer));
    }
    return out;
  }
}
