import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/math/linear.dart';
import 'package:study_app/math/math_result.dart';
import 'math_helpers.dart';

void main() {
  group('معادلة خطية', () {
    test('2x + 3 = 7 ⇒ x = 2', () {
      expectNear(LinearSolver.oneVariable(2, 3, 7).values, [2]);
    });
    test('3x - 1 = 2 ⇒ x = 1', () {
      expectNear(LinearSolver.oneVariable(3, -1, 2).values, [1]);
    });
    test('x + 5 = 0 ⇒ x = -5', () {
      expectNear(LinearSolver.oneVariable(1, 5, 0).values, [-5]);
    });
    test('0x + 5 = 5 ⇒ أي عدد', () {
      expect(LinearSolver.oneVariable(0, 5, 5).answer, 'أي عدد حقيقي');
    });
    test('0x + 5 = 3 ⇒ لا حل', () {
      expect(() => LinearSolver.oneVariable(0, 5, 3), throwsA(isA<MathError>()));
    });
  });

  group('نظام معادلتين', () {
    test('x + y = 3، x - y = 1 ⇒ (2, 1)', () {
      expectNear(LinearSolver.system2(1, 1, 3, 1, -1, 1).values, [2, 1]);
    });
    test('2x + 3y = 8، 4x - y = 2 ⇒ (1, 2)', () {
      expectNear(LinearSolver.system2(2, 3, 8, 4, -1, 2).values, [1, 2]);
    });
    test('متوازيان متباعدان لا حل', () {
      expect(() => LinearSolver.system2(1, 1, 2, 1, 1, 5), throwsA(isA<MathError>()));
    });
    test('نفس المعادلة مرتين ⇒ لا نهائي', () {
      expect(LinearSolver.system2(1, 1, 2, 2, 2, 4).answer, contains('لا نهائي'));
    });
  });

  group('معادلة تربيعية', () {
    test('x² - 5x + 6 = 0 ⇒ 3 و 2', () {
      expectNear(LinearSolver.quadratic(1, -5, 6).values, [3, 2]);
    });
    test('x² - 4x + 4 = 0 ⇒ جذر مكرر 2', () {
      expectNear(LinearSolver.quadratic(1, -4, 4).values, [2]);
    });
    test('x² - 2 = 0 ⇒ ±√2', () {
      final r = LinearSolver.quadratic(1, 0, -2);
      expectNear(r.values, [1.41421356, -1.41421356], eps: 1e-6);
    });
    test('x² + 1 = 0 ⇒ جذور مركّبة', () {
      final r = LinearSolver.quadratic(1, 0, 1);
      expect(r.values, isEmpty);
      expect(r.answer, contains('i'));
    });
    test('المعامل a = 0 يرمي خطأ', () {
      expect(() => LinearSolver.quadratic(0, 2, 1), throwsA(isA<MathError>()));
    });
  });
}
