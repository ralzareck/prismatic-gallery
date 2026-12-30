import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Future<Database>? _database;

  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'prismatic_gallery.db');
    final database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE brands (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            manufacturer TEXT NOT NULL,
            country TEXT NOT NULL,
            link TEXT NOT NULL,
            discontinued INTEGER,
            note TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE ranges (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            brandId TEXT NOT NULL,
            format TEXT NOT NULL,
            binder TEXT NOT NULL,
            defaultType TEXT NOT NULL,
            discontinued INTEGER,
            metallic INTEGER,
            note TEXT,
            FOREIGN KEY (brandId) REFERENCES brands(id)
          )
        ''');
        await db.execute('''
          CREATE TABLE paints (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            rangeId TEXT NOT NULL,
            type TEXT NOT NULL,
            colorHex TEXT NOT NULL,
            code TEXT,
            discontinued INTEGER NOT NULL DEFAULT 0,
            metallic INTEGER NOT NULL DEFAULT 0,
            notes TEXT NOT NULL DEFAULT '',
            FOREIGN KEY (rangeId) REFERENCES ranges(id)
          )
        ''');
        await db.execute('''
          CREATE TABLE owned_paint (
            id TEXT PRIMARY KEY,
            quantity INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (id) REFERENCES paints(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE paint_tags (
            paintId TEXT NOT NULL,
            tag TEXT NOT NULL,
            PRIMARY KEY (paintId, tag),
            FOREIGN KEY (paintId) REFERENCES paints(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE barcodes (
            value TEXT PRIMARY KEY,
            paintId TEXT NOT NULL,
            FOREIGN KEY (paintId) REFERENCES paints(id) ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX index_ranges_brandId ON ranges(brandId)',
        );
        await db.execute(
          'CREATE INDEX index_paints_rangeId ON paints(rangeId)',
        );
        await db.execute(
          'CREATE INDEX index_paint_tags_tag ON paint_tags(tag)',
        );
        await db.execute(
          'CREATE INDEX index_barcodes_paintId ON barcodes(paintId)',
        );
      },
    );
    await database.execute('PRAGMA foreign_keys = ON');
    return database;
  }
}
