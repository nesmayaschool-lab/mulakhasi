import 'arabic_text.dart';

class Summarizer {
  /// يختار أهم الجمل حسب تكرار كلماتها، ويعطي وزناً إضافياً للبداية
  static List<String> topSentences(String text, {int count = 5}) {
    final sents = ArabicText.sentences(text);
    if (sents.length <= count) return sents;

    final freq = <String, int>{};
    for (final s in sents) {
      for (final w in ArabicText.words(s)) {
        freq[w] = (freq[w] ?? 0) + 1;
      }
    }

    final scored = <MapEntry<int, double>>[];
    for (var i = 0; i < sents.length; i++) {
      final ws = ArabicText.words(sents[i]);
      if (ws.isEmpty) continue;
      final avg = ws.fold<double>(0.0, (a, w) => a + freq[w]!) / ws.length;
      final position = i < sents.length * 0.2 ? 1.2 : 1.0;
      scored.add(MapEntry(i, avg * position));
    }

    scored.sort((a, b) => b.value.compareTo(a.value));
    final picked = scored.take(count).map((e) => e.key).toList()..sort();
    return picked.map((i) => sents[i]).toList();
  }
}
