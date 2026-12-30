import 'package:sqflite/sqflite.dart';

import '../range/catalog_range_item.dart';
import 'catalog_paint.dart';
import 'paint.dart';
import 'types/paint_type.dart';

class PaintDao {
  PaintDao(this.db);

  final DatabaseExecutor db;

  Future<void> insert(Paint paint) async {
    await db.insert(
      'paints',
      paint.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Paint paint) async {
    await db.update(
      'paints',
      paint.toMap(),
      where: 'id = ?',
      whereArgs: [paint.id],
    );
  }

  Future<void> delete(Paint paint) async {
    await db.delete('paints', where: 'id = ?', whereArgs: [paint.id]);
  }

  Future<int> count() async {
    final rows = await db.rawQuery('SELECT COUNT(*) AS count FROM paints');
    return (rows.first['count'] as num).toInt();
  }

  Future<void> insertAll(List<Paint> items) async {
    for (final item in items) {
      await insert(item);
    }
  }

  Future<void> updateAll(List<Paint> items) async {
    for (final item in items) {
      await update(item);
    }
  }

  Future<void> deleteAll(List<Paint> items) async {
    for (final item in items) {
      await delete(item);
    }
  }

  Future<List<Paint>> getAll() async {
    final rows = await db.query('paints');
    return rows
        .map((row) => Paint.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<List<CatalogPaint>> filterCatalog({
    String? brandId,
    String? rangeId,
    String? query,
    PaintType? type,
    bool? metallic,
    bool includeDiscontinued = false,
  }) async {
    final conditions = <String>[];
    final arguments = <Object?>[];
    if (brandId != null) {
      conditions.add('r.brandId = ?');
      arguments.add(brandId);
    }
    if (rangeId != null) {
      conditions.add('p.rangeId = ?');
      arguments.add(rangeId);
    }
    if (query != null && query.isNotEmpty) {
      conditions.add("p.name LIKE '%' || ? || '%'");
      arguments.add(query);
    }
    if (type != null) {
      conditions.add('p.type = ?');
      arguments.add(type.name);
    }
    if (metallic != null) {
      conditions.add('p.metallic = ?');
      arguments.add(metallic ? 1 : 0);
    }
    if (!includeDiscontinued) {
      conditions.add('p.discontinued = 0');
    }
    final where =
        conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}';
    final rows = await db.rawQuery('''
      SELECT
        p.*,
        r.name AS rangeName,
        b.name AS brandName,
        COALESCE(op.quantity, 0) AS quantity
      FROM paints p
      LEFT JOIN owned_paint op ON op.id = p.id
      JOIN ranges r ON r.id = p.rangeId
      JOIN brands b ON b.id = r.brandId
      $where
      ORDER BY b.name, r.name, p.name
      ''', arguments);
    return rows
        .map((row) => CatalogPaint.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<List<CatalogRangeItem>> getRanges() async {
    final rows = await db.rawQuery('''
      SELECT DISTINCT r.id AS id, r.name AS name, b.name AS brandName
      FROM paints p
      JOIN ranges r ON r.id = p.rangeId
      JOIN brands b ON b.id = r.brandId
      ORDER BY r.name
    ''');
    return rows.map((row) {
      final map = Map<String, dynamic>.from(row);
      return CatalogRangeItem(
        id: map['id'] as String,
        name: map['name'] as String,
        brandName: map['brandName'] as String,
      );
    }).toList();
  }

  Future<List<PaintType>> getTypes() async {
    final rows = await db.rawQuery(
      'SELECT DISTINCT type FROM paints ORDER BY type',
    );
    return rows.map((row) => PaintType.from(row['type'] as String)).toList();
  }
}
