import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/math/math_result.dart';
import 'package:study_app/math/probability.dart';
import 'math_helpers.dart';

void main() {
  test('0! = 1', () => expect(Probability.factorial(0), BigInt.one));
  test('5! = 120', () => expect(Probability.factorial(5), BigInt.from(120)));
  test('C(5,2) = 10', () => expect(Probability.combination(5, 2), BigInt.from(10)));
  test('C(5,0) = 1', () => expect(Probability.combination(5, 0), BigInt.one));
  test('C(3,5) = 0', () => expect(Probability.combination(3, 5), BigInt.zero));
  test('C(60,30) بدقة كاملة', () {
    expect(Probability.combination(60, 30), Probability.factorial(60) ~/ (Probability.factorial(30) * Probability.factorial(30)));
  });
  test('P(5,2) = 20', () => expect(Probability.permutation(5, 2), BigInt.from(20)));

  test('المتممة', () => expectNear(Probability.complement(0.3).values, [0.7]));
  test('حادثتان مستقلتان', () {
    expectNear(Probability.independentAnd(0.5, 0.4).values, [0.2]);
  });
  test('قاعدة الجمع', () {
    expectNear(Probability.union(0.5, 0.4, 0.2).values, [0.7]);
  });
  test('قاعدة الجمع بتقاطع مستحيل', () {
    expect(() => Probability.union(0.2, 0.5, 0.3), throwsA(isA<MathError>()));
  });
  test('الاحتمال الشرطي', () {
    expectNear(Probability.conditional(0.2, 0.5).values, [0.4]);
  });
  test('الاحتمال الشرطي عند P(B)=0 يرمي خطأ', () {
    expect(() => Probability.conditional(0, 0), throwsA(isA<MathError>()));
  });
  test('نظرية بايز (اختبار طبي)', () {
    // P(D)=0.01، P(+|D)=0.99، P(+|غير D)=0.05 ⇒ 1/6 تقريباً
    expectNear(Probability.bayes(0.99, 0.01, 0.05).values, [1 / 6], eps: 1e-9);
  });
  test('ذو الحدين: C(3,2)·0.5^3', () {
    expectNear(Probability.binomial(3, 2, 0.5).values, [0.375]);
  });
  test('احتمال خارج المدى يرمي خطأ', () {
    expect(() => Probability.complement(1.2), throwsA(isA<MathError>()));
  });
}
