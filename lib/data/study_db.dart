import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../core/illustrator.dart';
import '../core/qa_generator.dart';

class StudyDb {
  static Database? _db;

  static Future<Database> get _database async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), 'study.db'),
      version: 2,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE cards(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            lesson TEXT,
            lang TEXT DEFAULT 'ar',
            question TEXT,
            answer TEXT,
            svg TEXT,
            interval_days INTEGER DEFAULT 0,
            due INTEGER DEFAULT 0
          )''');
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute("ALTER TABLE cards ADD COLUMN lang TEXT DEFAULT 'ar'");
        }
      },
    );
    return _db!;
  }

  static Future<void> saveCards(String lesson, String lang, List<QA> qas) async {
    final db = await _database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final qa in qas) {
      batch.insert('cards', {
        'lesson': lesson,
        'lang': lang,
        'question': qa.question,
        'answer': qa.answer,
        'svg': Illustrator.build(qa),
        'interval_days': 0,
        'due': now,
      });
    }
    await batch.commit(noResult: true);
  }

  static Future<List<Map<String, Object?>>> dueCards() async {
    final db = await _database;
    return db.query(
      'cards',
      where: 'due <= ?',
      whereArgs: [DateTime.now().millisecondsSinceEpoch],
      orderBy: 'due',
      limit: 30,
    );
  }

  /// quality: 0 = صعب، 1 = جيد، 2 = سهل
  static Future<void> review(int id, int interval, int quality) async {
    final int next;
    if (quality == 0) {
      next = 0;
    } else if (interval == 0) {
      next = 1;
    } else {
      next = interval * (quality == 1 ? 2 : 3);
    }
    final due = DateTime.now().add(Duration(days: next)).millisecondsSinceEpoch;
    final db = await _database;
    await db.update(
      'cards',
      {'interval_days': next, 'due': due},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
