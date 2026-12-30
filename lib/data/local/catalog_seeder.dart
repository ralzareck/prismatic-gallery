import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'barcode/barcode.dart';
import 'barcode/barcode_dao.dart';
import 'brand/brand.dart';
import 'brand/brand_dao.dart';
import 'paint/paint.dart';
import 'paint/paint_dao.dart';
import 'paint/types/paint_binder.dart';
import 'paint/types/paint_format.dart';
import 'paint/types/paint_type.dart';
import 'range/range.dart';
import 'range/range_dao.dart';
import 'tags/paint_tag.dart';
import 'tags/paint_tag_dao.dart';

class Diff<T> {
  const Diff({
    required this.toInsert,
    required this.toUpdate,
    required this.toDelete,
  });

  final List<T> toInsert;
  final List<T> toUpdate;
  final List<T> toDelete;
}

class CatalogSeeder {
  CatalogSeeder(this.db);

  final Database db;

  static const fallbackPaintFiles = [
    'catalog/paints/vallejo.pain.json',
    'catalog/paints/warhammer.paint.json',
  ];

  Future<void> syncIfNeeded() async {
    final hash = await computeCatalogHash();
    final prefs = await SharedPreferences.getInstance();
    final paintDao = PaintDao(db);
    if (prefs.getString('content_hash') == hash && await paintDao.count() > 0) {
      return;
    }

    final brandsData = jsonDecode(
      await readAsset('catalog/brands.json'),
    ) as Map<String, dynamic>;
    final brands = <Brand>[];
    final ranges = <Range>[];
    final brandSlugByName = <String, String>{};
    final rangeSlugByKey = <String, String>{};

    for (final entry in brandsData.entries) {
      final brandKey = entry.key;
      final brand = entry.value as Map<String, dynamic>;
      final brandSlug = brand['slug'] as String? ?? slugify(brandKey);
      brandSlugByName[brandKey] = brandSlug;
      brands.add(
        Brand(
          id: brandSlug,
          name: brandKey,
          manufacturer: brand['manufacturer'] as String? ?? brandKey,
          country: brand['country'] as String? ?? '',
          link: brand['link'] as String? ?? '',
          discontinued: brand['discontinued'] as bool? ?? false,
          note: brand['note'] as String? ?? '',
        ),
      );

      final rangeData = brand['ranges'] as Map<String, dynamic>;
      for (final rangeEntry in rangeData.entries) {
        final rangeKey = rangeEntry.key;
        final range = rangeEntry.value as Map<String, dynamic>;
        final rangeSlug = range['slug'] as String? ?? slugify(rangeKey);
        ranges.add(
          Range(
            id: '$brandSlug-$rangeSlug',
            name: rangeKey,
            brandId: brandSlug,
            format: PaintFormat.from(range['format'] as String),
            binder: PaintBinder.from(range['binder'] as String),
            defaultType: PaintType.from(range['defaultType'] as String),
            discontinued: range['discontinued'] as bool? ?? false,
            metallic: range['metallic'] as bool? ?? false,
            note: range['note'] as String? ?? '',
          ),
        );
        rangeSlugByKey['$brandKey/$rangeKey'] = rangeSlug;
      }
    }

    final paintFiles = await getPaintFiles();
    final paintTags = <PaintTag>[];
    final barcodes = <Barcode>[];
    final paints = <Paint>[];

    for (final file in paintFiles) {
      final array = jsonDecode(await readAsset(file)) as List<dynamic>;
      for (final item in array) {
        final paint = item as Map<String, dynamic>;
        final brand = paint['brand'] as String;
        final range = paint['range'] as String;
        final brandSlug = brandSlugByName[brand]!;
        final rangeSlug = rangeSlugByKey['$brand/$range']!;
        final paintSlug =
            paint['slug'] as String? ?? slugify(paint['name'] as String);
        final paintId = '$brandSlug-$rangeSlug-$paintSlug';

        final tags = paint['tags'] as List<dynamic>?;
        if (tags != null) {
          for (final tag in tags) {
            paintTags.add(PaintTag(paintId: paintId, tag: tag.toString()));
          }
        }
        final barcodeValues = paint['barcode'] as List<dynamic>?;
        if (barcodeValues != null) {
          for (final barcode in barcodeValues) {
            barcodes.add(Barcode(value: barcode.toString(), paintId: paintId));
          }
        }

        paints.add(
          Paint(
            id: paintId,
            name: paint['name'] as String,
            rangeId: '$brandSlug-$rangeSlug',
            type: PaintType.from(paint['type'] as String),
            colorHex: paint['colorHex'] as String,
            code: paint['code']?.toString(),
            discontinued: paint['discontinued'] as bool? ?? false,
            metallic: paint['metallic'] as bool? ?? false,
          ),
        );
      }
    }

    await db.transaction((txn) async {
      final brandDao = BrandDao(txn);
      final rangeDao = RangeDao(txn);
      final txnPaintDao = PaintDao(txn);
      final paintTagDao = PaintTagDao(txn);
      final barcodeDao = BarcodeDao(txn);

      final brandDiff = diffById(
        brands,
        await brandDao.getAll(),
        (brand) => brand.id,
        (brand) => brand.toMap(),
      );
      if (brandDiff.toInsert.isNotEmpty) {
        await brandDao.insertAll(brandDiff.toInsert);
      }
      if (brandDiff.toUpdate.isNotEmpty) {
        await brandDao.updateAll(brandDiff.toUpdate);
      }

      final rangeDiff = diffById(
        ranges,
        await rangeDao.getAll(),
        (range) => range.id,
        (range) => range.toMap(),
      );
      if (rangeDiff.toInsert.isNotEmpty) {
        await rangeDao.insertAll(rangeDiff.toInsert);
      }
      if (rangeDiff.toUpdate.isNotEmpty) {
        await rangeDao.updateAll(rangeDiff.toUpdate);
      }

      final existingPaints = await txnPaintDao.getAll();
      final existingById = {
        for (final paint in existingPaints) paint.id: paint,
      };
      final desiredPaints = paints
          .map(
            (paint) =>
                paint.copyWith(notes: existingById[paint.id]?.notes ?? ''),
          )
          .toList();
      final paintDiff = diffById(
        desiredPaints,
        existingPaints,
        (paint) => paint.id,
        (paint) => paint.toMap(),
      );
      if (paintDiff.toInsert.isNotEmpty) {
        await txnPaintDao.insertAll(paintDiff.toInsert);
      }
      if (paintDiff.toUpdate.isNotEmpty) {
        await txnPaintDao.updateAll(paintDiff.toUpdate);
      }
      if (paintDiff.toDelete.isNotEmpty) {
        await txnPaintDao.deleteAll(paintDiff.toDelete);
      }

      final tagDiff = diffById(
        paintTags,
        await paintTagDao.getAll(),
        (tag) => '${tag.paintId}|${tag.tag}',
        (tag) => tag.toMap(),
      );
      if (tagDiff.toInsert.isNotEmpty) {
        await paintTagDao.insertAll(tagDiff.toInsert);
      }
      if (tagDiff.toDelete.isNotEmpty) {
        await paintTagDao.deleteAll(tagDiff.toDelete);
      }

      final barcodeDiff = diffById(
        barcodes,
        await barcodeDao.getAll(),
        (barcode) => barcode.value,
        (barcode) => barcode.toMap(),
      );
      if (barcodeDiff.toInsert.isNotEmpty) {
        await barcodeDao.insertAll(barcodeDiff.toInsert);
      }
      if (barcodeDiff.toUpdate.isNotEmpty) {
        await barcodeDao.updateAll(barcodeDiff.toUpdate);
      }
      if (barcodeDiff.toDelete.isNotEmpty) {
        await barcodeDao.deleteAll(barcodeDiff.toDelete);
      }

      if (rangeDiff.toDelete.isNotEmpty) {
        await rangeDao.deleteAll(rangeDiff.toDelete);
      }
      if (brandDiff.toDelete.isNotEmpty) {
        await brandDao.deleteAll(brandDiff.toDelete);
      }
    });

    await prefs.setString('content_hash', hash);
  }

  Future<List<String>> getPaintFiles() async {
    try {
      final manifest = jsonDecode(
        await rootBundle.loadString('AssetManifest.json'),
      ) as Map<String, dynamic>;
      final files = manifest.keys
          .where(
            (key) =>
                key.startsWith('assets/catalog/paints/') &&
                key.endsWith('.json'),
          )
          .map((key) => key.substring('assets/'.length))
          .toList()
        ..sort();
      if (files.isNotEmpty) return files;
    } catch (_) {}
    return List<String>.from(fallbackPaintFiles)..sort();
  }

  Future<String> computeCatalogHash() async {
    final paintFiles = await getPaintFiles();
    final files = ['catalog/brands.json', ...paintFiles];
    final buffer = StringBuffer();
    for (final file in files) {
      buffer.write(file);
      buffer.write(await readAsset(file));
    }
    return sha256.convert(utf8.encode(buffer.toString())).toString();
  }

  Future<String> readAsset(String path) =>
      rootBundle.loadString('assets/$path');

  String slugify(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp('[^a-z]+'), '-')
        .replaceAll(RegExp('-+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  Diff<T> diffById<T>(
    List<T> desired,
    List<T> existing,
    String Function(T) idOf,
    Map<String, dynamic> Function(T) toMap,
  ) {
    final existingById = {for (final item in existing) idOf(item): item};
    final desiredIds = desired.map(idOf).toSet();
    return Diff(
      toInsert: desired
          .where((item) => !existingById.containsKey(idOf(item)))
          .toList(),
      toUpdate: desired.where((item) {
        final id = idOf(item);
        final existingItem = existingById[id];
        return existingItem != null &&
            jsonEncode(toMap(existingItem)) != jsonEncode(toMap(item));
      }).toList(),
      toDelete:
          existing.where((item) => !desiredIds.contains(idOf(item))).toList(),
    );
  }
}
