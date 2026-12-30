import 'package:sqflite/sqflite.dart';

import 'catalog_paint.dart';
import 'owned_paint.dart';

class OwnedPaintDao {
  OwnedPaintDao(this.db);

  final DatabaseExecutor db;

  Future<void> insert(OwnedPaint paint) async {
    await db.insert(
      'owned_paint',
      paint.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> delete(String paintId) async {
    await db.delete('owned_paint', where: 'id = ?', whereArgs: [paintId]);
  }

  Future<void> incrementQuantity(String paintId) async {
    await db.rawUpdate(
      'UPDATE owned_paint SET quantity = quantity + 1 WHERE id = ?',
      [paintId],
    );
  }

  Future<void> decrementQuantity(String paintId) async {
    await db.rawUpdate(
      '''
      UPDATE owned_paint SET quantity = quantity - 1
      WHERE id = ? AND quantity > 1
      ''',
      [paintId],
    );
  }

  Future<void> addToCollection(String paintId) async {
    await db.insert(
        'owned_paint',
        {
          'id': paintId,
          'quantity': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore);
    await incrementQuantity(paintId);
  }

  Future<int> count() async {
    final rows = await db.rawQuery('SELECT COUNT(*) AS count FROM owned_paint');
    return (rows.first['count'] as num).toInt();
  }

  Future<List<CatalogPaint>> getOwned() async {
    final rows = await db.rawQuery('''
      SELECT
        p.*,
        b.name AS brandName,
        r.name AS rangeName,
        op.quantity AS quantity
      FROM owned_paint op
      JOIN paints p ON op.id = p.id
      JOIN ranges r ON r.id = p.rangeId
      JOIN brands b ON b.id = r.brandId
      ORDER BY p.name
    ''');
    return rows
        .map((row) => CatalogPaint.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }
}
