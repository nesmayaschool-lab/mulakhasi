import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/math/calculus.dart';
import 'package:study_app/math/math_result.dart';

void expectDerivative(String src, double x0) {
  final e = ExprParser.parse(src);
  final d = derive(e, 'x');
  const h = 1e-6;
  final numeric = (evalExpr(e, {'x': x0 + h}) - evalExpr(e, {'x': x0 - h})) / (2 * h);
  expect(evalExpr(d, {'x': x0}), closeTo(numeric, 1e-4), reason: '$src at $x0');
}

void expectAntiderivative(String src, double x0) {
  final e = ExprParser.parse(src);
  final f = integrate(e, 'x');
  if (f == null) {
    fail('لا يوجد تكامل لـ $src');
  }
  const h = 1e-6;
  final dF = (evalExpr(f, {'x': x0 + h}) - evalExpr(f, {'x': x0 - h})) / (2 * h);
  expect(dF, closeTo(evalExpr(e, {'x': x0}), 1e-4), reason: '$src at $x0');
}

void main() {
  group('المحلّل', () {
    test('الضرب الضمني 2x', () {
      expect(evalExpr(ExprParser.parse('2x+3'), {'x': 4}), closeTo(11, 1e-9));
    });
    test('الأس والسالب: -x^2 عند 3', () {
      expect(evalExpr(ExprParser.parse('-x^2'), {'x': 3}), closeTo(-9, 1e-9));
    });
    test('الأقواس والضرب الضمني x(x+1)', () {
      expect(evalExpr(ExprParser.parse('x(x+1)'), {'x': 2}), closeTo(6, 1e-9));
    });
    test('الثوابت pi و e', () {
      expect(evalExpr(ExprParser.parse('pi')), closeTo(3.14159265, 1e-6));
      expect(evalExpr(ExprParser.parse('e')), closeTo(2.7182818, 1e-6));
    });
    test('تعبير ناقص يرمي خطأ', () {
      expect(() => ExprParser.parse('2+'), throwsA(isA<MathError>()));
    });
    test('قوس غير مغلق يرمي خطأ', () {
      expect(() => ExprParser.parse('(x+1'), throwsA(isA<MathError>()));
    });
  });

  group('الاشتقاق', () {
    test('قوى ومجاميع', () {
      expectDerivative('x^3', 2);
      expectDerivative('2*x^2+3*x', 1);
    });
    test('الضرب والقسمة', () {
      expectDerivative('sin(x)*x', 1);
      expectDerivative('1/(x^2+1)', 1);
    });
    test('الدوال المثلثية والأسية واللوغاريتمية', () {
      expectDerivative('exp(2*x)', 0.5);
      expectDerivative('ln(x)/x', 2);
      expectDerivative('tan(x)', 0.5);
      expectDerivative('cos(3*x)', 0.7);
    });
    test('الجذور والأسس المتغيرة', () {
      expectDerivative('sqrt(x)', 4);
      expectDerivative('x^x', 2);
      expectDerivative('e^x', 1.5);
      expectDerivative('(x+1)^3', 2);
    });
    test('مشتقة ثابت صفر', () {
      expect(show(derive(ExprParser.parse('7'), 'x')), '0');
    });
    test('نتيجة جاهزة مع قيمة عند نقطة', () {
      final r = derivativeResult('x^2', 'x', at: 3);
      expect(r.values.first, closeTo(6, 1e-9));
    });
  });

  group('التكامل غير المحدد', () {
    test('قوى وكثيرات حدود', () {
      expectAntiderivative('x^2', 1.5);
      expectAntiderivative('3*x^2+2*x+1', 2);
    });
    test('المثلثية والأسية', () {
      expectAntiderivative('sin(x)', 1);
      expectAntiderivative('cos(2*x)', 0.3);
      expectAntiderivative('exp(3*x)', 0.2);
    });
    test('الكسور من الصيغة c/(ax+b) و 1/x', () {
      expectAntiderivative('1/x', 2);
      expectAntiderivative('1/(2*x+3)', 1);
    });
    test('قوة لدالة خطية', () {
      expectAntiderivative('(2*x+1)^4', 0.5);
    });
    test('اللوغاريتم', () {
      expectAntiderivative('ln(x)', 2);
    });
    test('الجذر', () {
      expectAntiderivative('sqrt(x)', 4);
    });
    test('صيغة غير مدعومة ترمي خطأ واضحاً', () {
      expect(() => indefiniteResult('x*exp(x^2)', 'x'), throwsA(isA<MathError>()));
    });
  });

  group('التكامل المحدد', () {
    test('قيم معروفة', () {
      expect(definiteResult('x^2', 'x', 0, 1).values.first, closeTo(1 / 3, 1e-9));
      expect(definiteResult('sin(x)', 'x', 0, pi).values.first, closeTo(2, 1e-9));
      expect(definiteResult('2*x+3', 'x', 0, 2).values.first, closeTo(10, 1e-9));
      expect(definiteResult('exp(x)', 'x', 0, 1).values.first, closeTo(exp(1) - 1, 1e-9));
    });
    test('1/x من 1 إلى e', () {
      expect(definiteResult('1/x', 'x', 1, exp(1)).values.first, closeTo(1, 1e-9));
    });
    test('1/x من 1 إلى 2 تساوي ln 2', () {
      expect(definiteResult('1/x', 'x', 1, 2).values.first, closeTo(0.6931471806, 1e-9));
    });
    test('صيغة بلا جدول تُحسب عددياً', () {
      final r = definiteResult('x*exp(x^2)', 'x', 0, 1);
      expect(r.values.first, closeTo((exp(1) - 1) / 2, 1e-3));
    });
  });
}
