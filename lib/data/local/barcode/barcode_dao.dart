import 'package:sqflite/sqflite.dart';

import '../paint/paint.dart';
import 'barcode.dart';

class BarcodeDao {
  BarcodeDao(this.db);

  final DatabaseExecutor db;

  Future<void> insertAll(List<Barcode> items) async {
    for (final item in items) {
      await db.insert(
        'barcodes',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> updateAll(List<Barcode> items) async {
    for (final item in items) {
      await db.update(
        'barcodes',
        item.toMap(),
        where: 'value = ?',
        whereArgs: [item.value],
      );
    }
  }

  Future<void> deleteAll(List<Barcode> items) async {
    for (final item in items) {
      await db.delete('barcodes', where: 'value = ?', whereArgs: [item.value]);
    }
  }

  Future<List<Barcode>> getAll() async {
    final rows = await db.query('barcodes');
    return rows
        .map((row) => Barcode.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<Paint?> findByBarcode(String barcode) async {
    final rows = await db.rawQuery(
      '''
      SELECT p.* FROM paints p
      JOIN barcodes b ON b.paintId = p.id
      WHERE b.value = ?
      ''',
      [barcode],
    );
    if (rows.isEmpty) return null;
    return Paint.fromMap(Map<String, dynamic>.from(rows.first));
  }

  Future<List<String>> getValuesForPaint(String paintId) async {
    final rows = await db.query(
      'barcodes',
      columns: ['value'],
      where: 'paintId = ?',
      whereArgs: [paintId],
    );
    return rows.map((row) => row['value'] as String).toList();
  }
}
