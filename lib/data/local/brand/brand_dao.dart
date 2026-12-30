import 'package:sqflite/sqflite.dart';

import 'brand.dart';

class BrandDao {
  BrandDao(this.db);

  final DatabaseExecutor db;

  Future<void> insertAll(List<Brand> items) async {
    for (final item in items) {
      await db.insert('brands', item.toMap());
    }
  }

  Future<void> updateAll(List<Brand> items) async {
    for (final item in items) {
      await db.update(
        'brands',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
    }
  }

  Future<void> deleteAll(List<Brand> items) async {
    for (final item in items) {
      await db.delete('brands', where: 'id = ?', whereArgs: [item.id]);
    }
  }

  Future<List<Brand>> getAll() async {
    final rows = await db.query('brands');
    return rows
        .map((row) => Brand.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<Brand?> get(String? brandId) async {
    final rows = await db.query(
      'brands',
      where: 'id = ?',
      whereArgs: [brandId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Brand.fromMap(Map<String, dynamic>.from(rows.first));
  }

  Future<int> count() async {
    final rows = await db.rawQuery('SELECT COUNT(*) AS count FROM brands');
    return (rows.first['count'] as num).toInt();
  }
}
