import 'package:sqflite/sqflite.dart';

import '../paint/paint.dart';
import 'paint_tag.dart';

class PaintTagDao {
  PaintTagDao(this.db);

  final DatabaseExecutor db;

  Future<void> insertAll(List<PaintTag> items) async {
    for (final item in items) {
      await db.insert(
        'paint_tags',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> deleteAll(List<PaintTag> items) async {
    for (final item in items) {
      await db.delete(
        'paint_tags',
        where: 'paintId = ? AND tag = ?',
        whereArgs: [item.paintId, item.tag],
      );
    }
  }

  Future<List<PaintTag>> getAll() async {
    final rows = await db.query('paint_tags');
    return rows
        .map((row) => PaintTag.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<List<Paint>> findByTag(String tag) async {
    final rows = await db.rawQuery(
      '''
      SELECT p.* FROM paints p
      JOIN paint_tags pt ON pt.paintId = p.id
      WHERE pt.tag = ?
      ''',
      [tag],
    );
    return rows
        .map((row) => Paint.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }
}
