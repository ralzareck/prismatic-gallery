import 'package:sqflite/sqflite.dart';

import 'range.dart';

class RangeDao {
  RangeDao(this.db);

  final DatabaseExecutor db;

  Future<void> insertAll(List<Range> items) async {
    for (final item in items) {
      await db.insert('ranges', item.toMap());
    }
  }

  Future<void> updateAll(List<Range> items) async {
    for (final item in items) {
      await db.update(
        'ranges',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
    }
  }

  Future<void> deleteAll(List<Range> items) async {
    for (final item in items) {
      await db.delete('ranges', where: 'id = ?', whereArgs: [item.id]);
    }
  }

  Future<List<Range>> getAll() async {
    final rows = await db.query('ranges');
    return rows
        .map((row) => Range.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }
}
