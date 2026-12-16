import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/math/math_result.dart';
import 'package:study_app/math/stats.dart';
import 'math_helpers.dart';

void main() {
  final data = <double>[2, 4, 4, 4, 5, 5, 7, 9];

  test('الوسط الحسابي', () => expect(Stats.mean(data), closeTo(5, 1e-9)));
  test('الوسيط لعدد زوجي', () => expect(Stats.median(data), closeTo(4.5, 1e-9)));
  test('الوسيط لعدد فردي', () => expect(Stats.median(<double>[3, 1, 2]), closeTo(2, 1e-9)));
  test('المنوال', () => expectNear(Stats.modes(data), [4]));
  test('لا منوال', () => expect(Stats.modes(<double>[1, 2, 3]), isEmpty));
  test('منوالان', () => expectNear(Stats.modes(<double>[1, 1, 2, 2, 3]), [1, 2]));
  test('المدى', () => expect(Stats.range(data), closeTo(7, 1e-9)));
  test('التباين للمجتمع', () => expect(Stats.variance(data), closeTo(4, 1e-9)));
  test('الانحراف المعياري للمجتمع', () => expect(Stats.stdDev(data), closeTo(2, 1e-9)));
  test('التباين للعينة', () => expect(Stats.variance(data, sample: true), closeTo(32 / 7, 1e-9)));
  test('الربيعيات', () {
    final (q1, q3) = Stats.quartiles(<double>[1, 2, 3, 4, 5, 6, 7, 8]);
    expect(q1, closeTo(2.5, 1e-9));
    expect(q3, closeTo(6.5, 1e-9));
  });
  test('تباين العينة بقيمة واحدة يرمي خطأ', () {
    expect(() => Stats.variance(<double>[5], sample: true), throwsA(isA<MathError>()));
  });
  test('قائمة فارغة ترمي خطأ', () {
    expect(() => Stats.mean(<double>[]), throwsA(isA<MathError>()));
  });
  test('describe يعيد القيم الثلاث', () {
    expectNear(Stats.describe(data).values, [5, 4.5, 2]);
  });
}
