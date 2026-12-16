import 'dart:math';
import 'arabic_text.dart';
import 'qa_generator.dart';

/// يولّد رسماً توضيحياً بصيغة SVG محلياً بدون أي خدمة خارجية
class Illustrator {
  static String build(QA qa) {
    final items = qa.answer
        .split(RegExp(r'[،,؛;]'))
        .map((e) => e.trim())
        .where((e) => e.length > 1 && e.length < 60)
        .toList();

    if (items.length >= 3) return _flow(items.take(6).toList());

    final related = qa.answer
        .split(RegExp(r'\s+'))
        .map(ArabicText.clean)
        .where((w) => ArabicText.words(w).isNotEmpty)
        .toSet()
        .take(6)
        .toList();
    return _mindMap(qa.keyword, related);
  }

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static String _shorten(String s, [int max = 26]) =>
      s.length > max ? '${s.substring(0, max)}…' : s;

  static String _flow(List<String> items) {
    const w = 320;
    const h = 52;
    const gap = 30;
    final height = items.length * h + (items.length - 1) * gap + 20;
    final sb = StringBuffer(
        '<svg xmlns="http://www.w3.org/2000/svg" width="$w" height="$height" font-family="sans-serif">');

    for (var i = 0; i < items.length; i++) {
      final y = 10 + i * (h + gap);
      sb.write(
          '<rect x="20" y="$y" width="${w - 40}" height="$h" rx="12" fill="#E8F0FE" stroke="#1A73E8" stroke-width="2"/>');
      sb.write(
          '<text x="${w / 2}" y="${y + h / 2 + 6}" font-size="15" text-anchor="middle" fill="#202124">${_esc(_shorten(items[i]))}</text>');
      if (i < items.length - 1) {
        final top = y + h;
        final bottom = top + gap;
        sb.write(
            '<line x1="${w / 2}" y1="$top" x2="${w / 2}" y2="${bottom - 6}" stroke="#5F6368" stroke-width="2"/>');
        sb.write(
            '<polygon points="${w / 2},$bottom ${w / 2 - 6},${bottom - 8} ${w / 2 + 6},${bottom - 8}" fill="#5F6368"/>');
      }
    }
    sb.write('</svg>');
    return sb.toString();
  }

  static String _mindMap(String center, List<String> related) {
    const size = 340.0;
    const cx = size / 2;
    const cy = size / 2;
    const r = 115.0;
    final n = max(related.length, 1);
    final sb = StringBuffer(
        '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" font-family="sans-serif">');

    for (var i = 0; i < related.length; i++) {
      final angle = 2 * pi * i / n - pi / 2;
      final x = cx + r * cos(angle);
      final y = cy + r * sin(angle);
      sb.write(
          '<line x1="$cx" y1="$cy" x2="$x" y2="$y" stroke="#9AA0A6" stroke-width="2"/>');
      sb.write(
          '<circle cx="$x" cy="$y" r="34" fill="#FEF7E0" stroke="#F9AB00" stroke-width="2"/>');
      sb.write(
          '<text x="$x" y="${y + 5}" font-size="12" text-anchor="middle" fill="#202124">${_esc(_shorten(related[i], 12))}</text>');
    }

    sb.write('<circle cx="$cx" cy="$cy" r="48" fill="#1A73E8"/>');
    sb.write(
        '<text x="$cx" y="${cy + 6}" font-size="15" text-anchor="middle" fill="#FFFFFF">${_esc(_shorten(center, 14))}</text>');
    sb.write('</svg>');
    return sb.toString();
  }
}
