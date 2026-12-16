import 'dart:math';
import 'math_result.dart';

class Probability {
  static BigInt factorial(int n) {
    if (n < 0) throw const MathError('العاملي لعدد سالب غير معرّف');
    var r = BigInt.one;
    for (var i = 2; i <= n; i++) {
      r *= BigInt.from(i);
    }
    return r;
  }

  /// nCr بدقة كاملة
  static BigInt combination(int n, int r) {
    if (n < 0 || r < 0 || r > n) return BigInt.zero;
    var res = BigInt.one;
    for (var i = 1; i <= r; i++) {
      res = res * BigInt.from(n - r + i) ~/ BigInt.from(i);
    }
    return res;
  }

  /// nPr بدقة كاملة
  static BigInt permutation(int n, int r) {
    if (n < 0 || r < 0 || r > n) return BigInt.zero;
    var res = BigInt.one;
    for (var i = 0; i < r; i++) {
      res *= BigInt.from(n - i);
    }
    return res;
  }

  static double _p(double p) {
    if (p.isNaN || p < 0 || p > 1) {
      throw const MathError('الاحتمال يجب أن يكون بين 0 و1');
    }
    return p;
  }

  static MathResult _result(String topic, List<MathStep> steps, double r) =>
      MathResult(topic: topic, steps: steps, answer: formatNum(r), values: [r]);

  static MathResult complement(double p) {
    _p(p);
    final r = 1 - p;
    return _result('prob_complement', [
      MathStep("P(A') = 1 - ${formatNum(p)} = ${formatNum(r)}"),
    ], r);
  }

  static MathResult independentAnd(double pa, double pb) {
    _p(pa);
    _p(pb);
    final r = pa * pb;
    return _result('prob_independent', [
      MathStep('حادثتان مستقلتان: P(A∩B) = P(A) × P(B)'),
      MathStep('= ${formatNum(pa)} × ${formatNum(pb)} = ${formatNum(r)}'),
    ], r);
  }

  /// قاعدة الجمع: P(A∪B) = P(A) + P(B) - P(A∩B)
  static MathResult union(double pa, double pb, double pab) {
    _p(pa);
    _p(pb);
    _p(pab);
    if (pab > min(pa, pb)) {
      throw const MathError('P(A∩B) لا يمكن أن تتجاوز P(A) أو P(B)');
    }
    final r = pa + pb - pab;
    return _result('prob_union', [
      MathStep('P(A∪B) = P(A) + P(B) - P(A∩B)'),
      MathStep('= ${formatNum(pa)} + ${formatNum(pb)} - ${formatNum(pab)} = ${formatNum(r)}'),
    ], r);
  }

  /// P(A|B) = P(A∩B) / P(B)
  static MathResult conditional(double pab, double pb) {
    _p(pab);
    _p(pb);
    if (pb == 0) throw const MathError('P(B) يجب أن تكون أكبر من صفر');
    final r = pab / pb;
    return _result('prob_conditional', [
      MathStep('P(A|B) = P(A∩B) / P(B)'),
      MathStep('= ${formatNum(pab)} / ${formatNum(pb)} = ${formatNum(r)}'),
    ], r);
  }

  /// نظرية بايز: P(A|B) = P(B|A)P(A) / [P(B|A)P(A) + P(B|A')P(A')]
  static MathResult bayes(double pBgivenA, double pA, double pBgivenNotA) {
    _p(pBgivenA);
    _p(pA);
    _p(pBgivenNotA);
    final pNotA = 1 - pA;
    final numerator = pBgivenA * pA;
    final denominator = numerator + pBgivenNotA * pNotA;
    if (denominator == 0) throw const MathError('المقام يساوي صفراً');
    final r = numerator / denominator;
    return _result('prob_bayes', [
      MathStep("P(A') = 1 - P(A) = ${formatNum(pNotA)}"),
      MathStep('البسط = P(B|A)·P(A) = ${formatNum(numerator)}'),
      MathStep('المقام = البسط + P(B|A\')·P(A\') = ${formatNum(denominator)}'),
      MathStep('P(A|B) = ${formatNum(r)}'),
    ], r);
  }

  /// توزيع ذي الحدين: P(X=k) = nCk · p^k · (1-p)^(n-k)
  static MathResult binomial(int n, int k, double p) {
    _p(p);
    if (n < 0 || k < 0 || k > n) {
      throw const MathError('قيم n و k غير صالحة');
    }
    final c = combination(n, k).toDouble();
    final r = c * pow(p, k).toDouble() * pow(1 - p, n - k).toDouble();
    return _result('prob_binomial', [
      MathStep('C(${n},${k}) = ${combination(n, k)}'),
      MathStep('P(X=$k) = C(${n},${k}) · ${formatNum(p)}^$k · ${formatNum(1 - p)}^${n - k}'),
      MathStep('= ${formatNum(r)}'),
    ], r);
  }
}
