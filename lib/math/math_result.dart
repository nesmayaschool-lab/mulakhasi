class MathStep {
  final String text;
  const MathStep(this.text);
}

class MathResult {
  final String topic;
  final List<MathStep> steps;
  final String answer;
  /// القيم العددية للنتيجة، تُستخدم في الاختبارات وفي عرض الرسوم لاحقاً
  final List<double> values;

  const MathResult({
    required this.topic,
    required this.steps,
    required this.answer,
    this.values = const [],
  });
}

class MathError implements Exception {
  final String message;
  const MathError(this.message);
  @override
  String toString() => message;
}

/// تنسيق الأرقام: بلا كسور زائدة، وبأربع منازل عشرية كحد أقصى
String formatNum(double x) {
  if (x.isNaN || x.isInfinite) {
    throw const MathError('نتيجة غير معرّفة');
  }
  if (x == x.roundToDouble() && x.abs() < 1e15) {
    return x.toInt().toString();
  }
  var s = x.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '');
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  return s;
}
