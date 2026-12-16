import 'dart:math';
import 'math_result.dart';

class Stats {
  static List<double> _sorted(List<double> data) {
    if (data.isEmpty) throw const MathError('لا توجد بيانات');
    return [...data]..sort();
  }

  static double mean(List<double> data) {
    _sorted(data);
    return data.reduce((a, b) => a + b) / data.length;
  }

  static double median(List<double> data) {
    final s = _sorted(data);
    final n = s.length;
    return n.isOdd ? s[n ~/ 2] : (s[n ~/ 2 - 1] + s[n ~/ 2]) / 2;
  }

  /// كل القيم المنوالية، أو قائمة فارغة إذا لم يتكرر شيء
  static List<double> modes(List<double> data) {
    _sorted(data);
    final counts = <double, int>{};
    for (final x in data) {
      counts[x] = (counts[x] ?? 0) + 1;
    }
    final maxCount = counts.values.reduce((a, b) => a > b ? a : b);
    if (maxCount == 1) return [];
    return counts.entries
        .where((e) => e.value == maxCount)
        .map((e) => e.key)
        .toList()
      ..sort();
  }

  static double range(List<double> data) {
    final s = _sorted(data);
    return s.last - s.first;
  }

  static double variance(List<double> data, {bool sample = false}) {
    final m = mean(data);
    final sumSq = data.fold<double>(0, (acc, x) => acc + (x - m) * (x - m));
    if (sample) {
      if (data.length < 2) {
        throw const MathError('تباين العينة يحتاج قيمتين على الأقل');
      }
      return sumSq / (data.length - 1);
    }
    return sumSq / data.length;
  }

  static double stdDev(List<double> data, {bool sample = false}) =>
      sqrt(variance(data, sample: sample));

  /// Q1 و Q3 بطريقة نصفي البيانات، وتُستبعد الوسيطة عند عدد فردي
  static (double, double) quartiles(List<double> data) {
    final s = _sorted(data);
    if (s.length < 2) {
      throw const MathError('الربيعيات تحتاج قيمتين على الأقل');
    }
    final half = s.length ~/ 2;
    return (median(s.sublist(0, half)), median(s.sublist(s.length - half)));
  }

  static MathResult describe(List<double> data) {
    final m = mean(data);
    final med = median(data);
    final sd = stdDev(data);
    return MathResult(
      topic: 'describe',
      steps: [
        MathStep('عدد القيم: ${data.length}'),
        MathStep('الوسط الحسابي = ${formatNum(m)}'),
        MathStep('الوسيط = ${formatNum(med)}'),
        MathStep('الانحراف المعياري للمجتمع = ${formatNum(sd)}'),
      ],
      answer: 'الوسط ${formatNum(m)}، الوسيط ${formatNum(med)}',
      values: [m, med, sd],
    );
  }
}
