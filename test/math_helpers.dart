import 'package:flutter_test/flutter_test.dart';

void expectNear(List<double> actual, List<double> expected, {double eps = 1e-9}) {
  expect(actual.length, expected.length);
  for (var i = 0; i < expected.length; i++) {
    expect(actual[i], closeTo(expected[i], eps));
  }
}
