import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../data/local/paint/catalog_paint.dart';
import '../../data/local/paint/owned_paint_dao.dart';

class PaintsViewModel extends ChangeNotifier {
  PaintsViewModel(Database db) : _dao = OwnedPaintDao(db) {
    load();
  }

  final OwnedPaintDao _dao;

  List<CatalogPaint> _items = [];
  bool _loading = false;
  String? _error;

  List<CatalogPaint> get items => _items;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _items = await _dao.getOwned();
      _error = null;
    } catch (error) {
      _error = error.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> increment(CatalogPaint item) async {
    await _dao.incrementQuantity(item.paint.id);
    await load();
  }

  Future<void> decrement(CatalogPaint item) async {
    if (item.quantity > 1) {
      await _dao.decrementQuantity(item.paint.id);
    } else {
      await _dao.delete(item.paint.id);
    }
    await load();
  }

  Future<void> remove(CatalogPaint item) async {
    await _dao.delete(item.paint.id);
    await load();
  }
}
