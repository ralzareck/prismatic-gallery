import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../data/local/paint/catalog_paint.dart';
import '../../data/local/paint/owned_paint_dao.dart';
import '../../data/local/paint/paint.dart';
import '../../data/local/paint/paint_dao.dart';
import '../../data/local/paint/types/paint_type.dart';
import '../../data/local/range/catalog_range_item.dart';
import 'catalog_filters.dart';

class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(Database db)
      : _paintDao = PaintDao(db),
        _ownedPaintDao = OwnedPaintDao(db) {
    load();
  }

  final PaintDao _paintDao;
  final OwnedPaintDao _ownedPaintDao;

  final CatalogFilters _filters = CatalogFilters();
  List<CatalogRangeItem> _ranges = [];
  List<PaintType> _types = [];
  List<CatalogPaint> _items = [];
  bool _loading = false;
  String? _error;

  CatalogFilters get filters => _filters;
  List<CatalogRangeItem> get ranges => _ranges;
  List<PaintType> get types => _types;
  List<CatalogPaint> get items => _items;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _ranges = await _paintDao.getRanges();
      _types = await _paintDao.getTypes();
      await loadItems();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadItems() async {
    _loading = true;
    notifyListeners();
    try {
      _items = await _paintDao.filterCatalog(
        brandId: _filters.brandId,
        rangeId: _filters.rangeId,
        query: _filters.query,
        type: _filters.type,
        metallic: _filters.metallic,
        includeDiscontinued: _filters.includeDiscontinued,
      );
      _error = null;
    } catch (error) {
      _error = error.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void toggleRange(String value) {
    _filters.rangeId = _filters.rangeId == value ? null : value;
    notifyListeners();
    loadItems();
  }

  void toggleType(PaintType value) {
    _filters.type = _filters.type == value ? null : value;
    notifyListeners();
    loadItems();
  }

  void cycleMetallic() {
    _filters.metallic = switch (_filters.metallic) {
      null => true,
      true => false,
      false => null,
    };
    notifyListeners();
    loadItems();
  }

  void setIncludeDiscontinued(bool value) {
    _filters.includeDiscontinued = value;
    notifyListeners();
    loadItems();
  }

  void setQuery(String value) {
    _filters.query = value.isEmpty ? null : value;
    loadItems();
  }

  Future<void> addToCollection(Paint paint) async {
    await _ownedPaintDao.addToCollection(paint.id);
    await loadItems();
  }
}
