import 'dart:math';
import 'math_result.dart';

class LinearSolver {
  /// ax + b = c
  static MathResult oneVariable(double a, double b, double c) {
    final steps = <MathStep>[
      MathStep('المعادلة: ${formatNum(a)}x + ${formatNum(b)} = ${formatNum(c)}'),
      MathStep('نطرح ${formatNum(b)} من الطرفين: ${formatNum(a)}x = ${formatNum(c - b)}'),
    ];
    if (a == 0) {
      if (c - b == 0) {
        return MathResult(topic: 'linear1', steps: steps, answer: 'أي عدد حقيقي');
      }
      throw const MathError('المعادلة لا تملك حلاً');
    }
    final x = (c - b) / a;
    steps.add(MathStep('نقسم على ${formatNum(a)}: x = ${formatNum(x)}'));
    return MathResult(
      topic: 'linear1',
      steps: steps,
      answer: 'x = ${formatNum(x)}',
      values: [x],
    );
  }

  /// نظام معادلتين: a1x + b1y = c1 و a2x + b2y = c2
  static MathResult system2(
      double a1, double b1, double c1, double a2, double b2, double c2) {
    final steps = <MathStep>[
      MathStep(
          'النظام: ${formatNum(a1)}x + ${formatNum(b1)}y = ${formatNum(c1)}، '
          'و ${formatNum(a2)}x + ${formatNum(b2)}y = ${formatNum(c2)}'),
    ];
    final det = a1 * b2 - a2 * b1;
    steps.add(MathStep('المحدِّد D = ${formatNum(det)}'));

    if (det == 0) {
      final zero1 = a1 == 0 && b1 == 0;
      final zero2 = a2 == 0 && b2 == 0;
      final inconsistent = (zero1 && c1 != 0) ||
          (zero2 && c2 != 0) ||
          (!zero1 && !zero2 && (a1 * c2 - a2 * c1 != 0 || b1 * c2 - b2 * c1 != 0));
      if (inconsistent) {
        throw const MathError('النظام لا يملك حلاً');
      }
      return MathResult(
        topic: 'system2',
        steps: steps,
        answer: 'عدد لا نهائي من الحلول',
      );
    }

    final x = (c1 * b2 - c2 * b1) / det;
    final y = (a1 * c2 - a2 * c1) / det;
    steps.add(MathStep('x = ${formatNum(x)}'));
    steps.add(MathStep('y = ${formatNum(y)}'));
    return MathResult(
      topic: 'system2',
      steps: steps,
      answer: 'x = ${formatNum(x)}، y = ${formatNum(y)}',
      values: [x, y],
    );
  }

  /// ax² + bx + c = 0
  static MathResult quadratic(double a, double b, double c) {
    if (a == 0) {
      throw const MathError('المعادلة ليست تربيعية، استخدم المعادلة الخطية');
    }
    final d = b * b - 4 * a * c;
    final steps = <MathStep>[
      MathStep('المعادلة: ${formatNum(a)}x² + ${formatNum(b)}x + ${formatNum(c)} = 0'),
      MathStep('المميّز D = b² - 4ac = ${formatNum(d)}'),
    ];

    if (d < 0) {
      final re = -b / (2 * a);
      final im = sqrt(-d) / (2 * a.abs());
      steps.add(const MathStep('D سالب، فالجذران مركّبان'));
      return MathResult(
        topic: 'quadratic',
        steps: steps,
        answer: 'x = ${formatNum(re)} ± ${formatNum(im)}i',
      );
    }

    if (d == 0) {
      final x = -b / (2 * a);
      steps.add(MathStep('D = 0 فالجذر مكرر: x = ${formatNum(x)}'));
      return MathResult(
        topic: 'quadratic',
        steps: steps,
        answer: 'x = ${formatNum(x)}',
        values: [x],
      );
    }

    final root = sqrt(d);
    final x1 = (-b + root) / (2 * a);
    final x2 = (-b - root) / (2 * a);
    steps.add(const MathStep('x = (-b ± √D) / 2a'));
    steps.add(MathStep('x₁ = ${formatNum(x1)}، x₂ = ${formatNum(x2)}'));
    return MathResult(
      topic: 'quadratic',
      steps: steps,
      answer: 'x₁ = ${formatNum(x1)}، x₂ = ${formatNum(x2)}',
      values: [x1, x2],
    );
  }
}
