import 'dart:math';
import 'math_result.dart';

/// ---------- شجرة التعبير ----------
sealed class Expr {
  const Expr();
}

class Num extends Expr {
  final double v;
  const Num(this.v);
}

class Var extends Expr {
  final String name;
  const Var(this.name);
}

class Bin extends Expr {
  final String op;
  final Expr a;
  final Expr b;
  const Bin(this.op, this.a, this.b);
}

class Neg extends Expr {
  final Expr a;
  const Neg(this.a);
}

class Fn extends Expr {
  final String name;
  final Expr a;
  const Fn(this.name, this.a);
}

const _funcs = {'sin', 'cos', 'tan', 'ln', 'exp', 'sqrt', 'abs'};

bool _isNumTok(String s) => RegExp(r'^\d').hasMatch(s);
bool _isIdentTok(String s) => RegExp(r'^[A-Za-z]').hasMatch(s);

/// ---------- المحلّل ----------
class ExprParser {
  final List<String> _t;
  int _i = 0;
  ExprParser._(this._t);

  static Expr parse(String src) {
    final tokens = _tokenize(src);
    final p = ExprParser._(tokens);
    final result = p._expr();
    if (p._i != p._t.length) throw const MathError('في التعبير جزء غير مفهوم');
    return result;
  }

  static List<String> _tokenize(String s) {
    final norm = s.replaceAll(' ', '')
        .replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-')
        .replaceAll('²', '^2').replaceAll('³', '^3');
    final toks = RegExp(r'\d+(\.\d+)?|[A-Za-z]+|[\+\-\*/\^\(\),]')
        .allMatches(norm).map((m) => m.group(0)!).toList();
    if (toks.join().length != norm.length) {
      throw const MathError('يوجد رمز غير مدعوم في المسألة');
    }
    // الضرب الضمني: 2x و x(x+1) و 2sin(x)
    final out = <String>[];
    for (final cur in toks) {
      if (out.isNotEmpty) {
        final prev = out.last;
        final prevIsValue = _isNumTok(prev) ||
            (_isIdentTok(prev) && !_funcs.contains(prev)) ||
            prev == ')';
        final curStartsValue = _isNumTok(cur) || _isIdentTok(cur) || cur == '(';
        if (prevIsValue && curStartsValue) out.add('*');
      }
      out.add(cur);
    }
    return out;
  }

  String? get _cur => _i < _t.length ? _t[_i] : null;

  bool _eat(String s) {
    if (_cur == s) {
      _i++;
      return true;
    }
    return false;
  }

  Expr _expr() {
    var e = _term();
    while (_cur == '+' || _cur == '-') {
      final op = _t[_i++];
      e = Bin(op, e, _term());
    }
    return e;
  }

  Expr _term() {
    var e = _unary();
    while (_cur == '*' || _cur == '/') {
      final op = _t[_i++];
      e = Bin(op, e, _unary());
    }
    return e;
  }

  Expr _unary() {
    if (_eat('-')) return Neg(_unary());
    return _power();
  }

  Expr _power() {
    final base = _primary();
    if (_eat('^')) return Bin('^', base, _unary());
    return base;
  }

  Expr _primary() {
    final c = _cur;
    if (c == null) throw const MathError('المسألة ناقصة');
    if (_isNumTok(c)) {
      _i++;
      return Num(double.parse(c));
    }
    if (c == '(') {
      _i++;
      final inner = _expr();
      if (!_eat(')')) throw const MathError('ينقص قوس ) في المسألة');
      return inner;
    }
    if (_isIdentTok(c)) {
      _i++;
      if (_funcs.contains(c)) {
        if (!_eat('(')) throw MathError('الدالة $c تحتاج قوساً بعدها');
        final arg = _expr();
        if (!_eat(')')) throw const MathError('ينقص قوس ) في المسألة');
        return Fn(c, arg);
      }
      if (c == 'pi') return const Num(pi);
      if (c == 'e') return Num(exp(1));
      return Var(c);
    }
    throw MathError('لم أفهم الرمز: $c');
  }
}

/// ---------- التقييم ----------
double evalExpr(Expr e, [Map<String, double> env = const {}]) {
  switch (e) {
    case Num(:final v):
      return v;
    case Var(:final name):
      final v = env[name];
      if (v == null) throw MathError('المتغير $name يحتاج قيمة');
      return v;
    case Neg(:final a):
      return -evalExpr(a, env);
    case Bin(:final op, :final a, :final b):
      final x = evalExpr(a, env);
      final y = evalExpr(b, env);
      switch (op) {
        case '+':
          return x + y;
        case '-':
          return x - y;
        case '*':
          return x * y;
        case '/':
          return x / y;
        case '^':
          return pow(x, y).toDouble();
      }
      throw const MathError('عملية غير معروفة');
    case Fn(:final name, :final a):
      final v = evalExpr(a, env);
      switch (name) {
        case 'sin':
          return sin(v);
        case 'cos':
          return cos(v);
        case 'tan':
          return tan(v);
        case 'ln':
          return log(v);
        case 'exp':
          return exp(v);
        case 'sqrt':
          return sqrt(v);
        case 'abs':
          return v.abs();
      }
      throw MathError('الدالة $name غير مدعومة');
  }
}

/// ---------- بناء التعبيرات مع تبسيط بسيط ----------
Expr nm(double v) => Num(v);
bool _isN(Expr e, [double? v]) => e is Num && (v == null || e.v == v);

Expr add(Expr a, Expr b) {
  if (_isN(a, 0)) return b;
  if (_isN(b, 0)) return a;
  if (a is Num && b is Num) return Num(a.v + b.v);
  return Bin('+', a, b);
}

Expr sub(Expr a, Expr b) {
  if (_isN(b, 0)) return a;
  if (a is Num && b is Num) return Num(a.v - b.v);
  return Bin('-', a, b);
}

Expr mul(Expr a, Expr b) {
  if (_isN(a, 0) || _isN(b, 0)) return const Num(0);
  if (_isN(a, 1)) return b;
  if (_isN(b, 1)) return a;
  if (a is Num && b is Num) return Num(a.v * b.v);
  return Bin('*', a, b);
}

Expr div(Expr a, Expr b) {
  if (_isN(a, 0)) return const Num(0);
  if (_isN(b, 1)) return a;
  if (a is Num && b is Num && b.v != 0) return Num(a.v / b.v);
  return Bin('/', a, b);
}

Expr pw(Expr a, Expr b) {
  if (_isN(b, 1)) return a;
  if (_isN(b, 0)) return const Num(1);
  if (a is Num && b is Num) return Num(pow(a.v, b.v).toDouble());
  return Bin('^', a, b);
}

Expr neg(Expr a) => a is Num ? Num(-a.v) : Neg(a);
Expr fn(String name, Expr a) => Fn(name, a);

bool hasVar(Expr e, String x) => switch (e) {
      Num() => false,
      Var(:final name) => name == x,
      Neg(:final a) => hasVar(a, x),
      Bin(:final a, :final b) => hasVar(a, x) || hasVar(b, x),
      Fn(:final a) => hasVar(a, x),
    };

String show(Expr e) => switch (e) {
      Num(:final v) => v == v.roundToDouble()
          ? v.toInt().toString()
          : v.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), ''),
      Var(:final name) => name,
      Neg(:final a) => '-${_wrap(a)}',
      Bin(:final op, :final a, :final b) =>
        op == '^' ? '${_wrap(a)}^${_wrap(b)}' : '${_wrap(a)} $op ${_wrap(b)}',
      Fn(:final name, :final a) => '$name(${show(a)})',
    };

String _wrap(Expr e) => (e is Num || e is Var || e is Fn) ? show(e) : '(${show(e)})';

/// ---------- الاشتقاق ----------
Expr derive(Expr e, String x) => switch (e) {
      Num() => const Num(0),
      Var(:final name) => name == x ? const Num(1) : const Num(0),
      Neg(:final a) => neg(derive(a, x)),
      Bin(:final op, :final a, :final b) => _deriveBin(op, a, b, x),
      Fn(:final name, :final a) => _deriveFn(name, a, x),
    };

Expr _deriveBin(String op, Expr a, Expr b, String x) {
  final da = derive(a, x);
  final db = derive(b, x);
  switch (op) {
    case '+':
      return add(da, db);
    case '-':
      return sub(da, db);
    case '*':
      return add(mul(da, b), mul(a, db));
    case '/':
      return div(sub(mul(da, b), mul(a, db)), pw(b, const Num(2)));
    case '^':
      {
        if (!hasVar(b, x)) {
          // d(a^n) = n · a^(n-1) · a'
          final nm1 = b is Num ? Num(b.v - 1) : sub(b, const Num(1));
          return mul(mul(b, pw(a, nm1)), da);
        }
        if (!hasVar(a, x)) {
          // d(c^u) = c^u · ln(c) · u'
          return mul(mul(pw(a, b), fn('ln', a)), db);
        }
        // d(u^v) = u^v · (v' ln u + v u' / u)
        return mul(pw(a, b), add(mul(db, fn('ln', a)), div(mul(b, da), a)));
      }
  }
  throw const MathError('عملية غير مدعومة في الاشتقاق');
}

Expr _deriveFn(String name, Expr a, String x) {
  final da = derive(a, x);
  switch (name) {
    case 'sin':
      return mul(fn('cos', a), da);
    case 'cos':
      return neg(mul(fn('sin', a), da));
    case 'tan':
      return div(da, pw(fn('cos', a), const Num(2)));
    case 'ln':
      return div(da, a);
    case 'exp':
      return mul(fn('exp', a), da);
    case 'sqrt':
      return div(da, mul(const Num(2), fn('sqrt', a)));
    case 'abs':
      return mul(div(a, fn('abs', a)), da);
  }
  throw MathError('لا يمكن اشتقاق الدالة $name في هذه الدفعة');
}

/// ---------- التكامل غير المحدد (الجداول الأساسية) ----------
class _Lin {
  final double slope;
  final double intercept;
  const _Lin(this.slope, this.intercept);
}

/// يتحقق أن التعبير خطي في x (ax+b) ويعيد a و b
_Lin? _linear(Expr e, String x) {
  final d1 = derive(e, x);
  if (hasVar(d1, x)) return null;
  final slope = evalExpr(d1);
  final intercept = evalExpr(e, {x: 0});
  const t = 2.0;
  final check = evalExpr(e, {x: t});
  if ((check - (slope * t + intercept)).abs() > 1e-9) return null;
  return _Lin(slope, intercept);
}

/// يعيد F(x) حيث F' = e، أو null إن لم تكن الصيغة مدعومة
Expr? integrate(Expr e, String x) {
  if (!hasVar(e, x)) return mul(e, Var(x));
  if (e is Var) return div(pw(e, nm(2)), nm(2));

  if (e is Neg) {
    final r = integrate(e.a, x);
    return r == null ? null : neg(r);
  }

  if (e is Bin) {
    final op = e.op;
    final a = e.a;
    final b = e.b;

    if (op == '+' || op == '-') {
      final ia = integrate(a, x);
      final ib = integrate(b, x);
      if (ia == null || ib == null) return null;
      return op == '+' ? add(ia, ib) : sub(ia, ib);
    }

    if (op == '*') {
      if (!hasVar(a, x)) {
        final r = integrate(b, x);
        return r == null ? null : mul(a, r);
      }
      if (!hasVar(b, x)) {
        final r = integrate(a, x);
        return r == null ? null : mul(b, r);
      }
      return null;
    }

    if (op == '/') {
      if (!hasVar(b, x)) {
        final r = integrate(a, x);
        return r == null ? null : div(r, b);
      }
      final lin = _linear(b, x);
      if (!hasVar(a, x) && lin != null && lin.slope != 0) {
        // ∫ c/(ax+b) = (c/a) · ln|ax+b|
        return div(mul(a, fn('ln', fn('abs', b))), nm(lin.slope));
      }
      return null;
    }

    if (op == '^') {
      if (hasVar(b, x)) return null;
      final lin = _linear(a, x);
      if (lin == null || lin.slope == 0) return null;
      final n = evalExpr(b);
      if (n == -1) return div(fn('ln', fn('abs', a)), nm(lin.slope));
      // ∫ (ax+b)^n = (ax+b)^(n+1) / (a(n+1))
      return div(pw(a, nm(n + 1)), nm(lin.slope * (n + 1)));
    }
    return null;
  }

  if (e is Fn) {
    final u = e.a;
    final lin = _linear(u, x);
    if (lin == null || lin.slope == 0) return null;
    final k = nm(lin.slope);
    switch (e.name) {
      case 'sin':
        return div(neg(fn('cos', u)), k);
      case 'cos':
        return div(fn('sin', u), k);
      case 'exp':
        return div(fn('exp', u), k);
      case 'ln':
        // ∫ ln(u) = (u·ln u - u) / a
        return div(sub(mul(u, fn('ln', u)), u), k);
      case 'sqrt':
        return integrate(Bin('^', u, const Num(0.5)), x);
    }
    return null;
  }
  return null;
}

/// ---------- نتائج جاهزة للشاشات ----------
MathResult derivativeResult(String src, String x, {double? at}) {
  final e = ExprParser.parse(src);
  final d = derive(e, x);
  final steps = <MathStep>[
    MathStep('الدالة: f($x) = ${show(e)}'),
    MathStep("المشتقة: f'($x) = ${show(d)}"),
  ];
  if (at == null) {
    return MathResult(topic: 'derivative', steps: steps, answer: show(d));
  }
  final value = evalExpr(d, {x: at});
  steps.add(MathStep("f'(${formatNum(at)}) = ${formatNum(value)}"));
  return MathResult(
    topic: 'derivative',
    steps: steps,
    answer: "f'(${formatNum(at)}) = ${formatNum(value)}",
    values: [value],
  );
}

MathResult indefiniteResult(String src, String x) {
  final e = ExprParser.parse(src);
  final f = integrate(e, x);
  if (f == null) {
    throw const MathError('هذه الصيغة تحتاج طريقة أعلى لم تُضف بعد (التعويض أو الأجزاء)');
  }
  final steps = <MathStep>[
    MathStep('المطلوب: ∫ ${show(e)} d$x'),
    MathStep('الدالة الأصلية: ${show(f)} + C'),
  ];
  return MathResult(topic: 'integral', steps: steps, answer: '${show(f)} + C');
}

MathResult definiteResult(String src, String x, double a, double b) {
  final e = ExprParser.parse(src);
  final f = integrate(e, x);
  final steps = <MathStep>[MathStep('∫ من ${formatNum(a)} إلى ${formatNum(b)} للدالة ${show(e)}')];
  if (f != null) {
    final value = evalExpr(f, {x: b}) - evalExpr(f, {x: a});
    steps.add(MathStep('الدالة الأصلية: ${show(f)}'));
    steps.add(MathStep('F(b) - F(a) = ${formatNum(value)}'));
    return MathResult(
      topic: 'integral_def',
      steps: steps,
      answer: formatNum(value),
      values: [value],
    );
  }
  final approx = _simpson(e, x, a, b, 2000);
  steps.add(const MathStep('لا توجد صيغة مغلقة من الجداول المدعومة، فالحساب عددي (تقريبي)'));
  return MathResult(
    topic: 'integral_def',
    steps: steps,
    answer: '${formatNum(approx)} (تقريبي)',
    values: [approx],
  );
}

double _simpson(Expr e, String x, double a, double b, int n) {
  final h = (b - a) / n;
  var s = evalExpr(e, {x: a}) + evalExpr(e, {x: b});
  for (var i = 1; i < n; i++) {
    final xi = a + i * h;
    s += evalExpr(e, {x: xi}) * (i.isOdd ? 4 : 2);
  }
  return s * h / 3;
}
