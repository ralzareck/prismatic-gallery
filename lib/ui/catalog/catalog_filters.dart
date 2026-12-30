import '../../data/local/paint/types/paint_type.dart';

class CatalogFilters {
  CatalogFilters({
    this.brandId,
    this.rangeId,
    this.type,
    this.metallic,
    this.includeDiscontinued = false,
    this.query,
  });

  String? brandId;
  String? rangeId;
  PaintType? type;
  bool? metallic;
  bool includeDiscontinued;
  String? query;
}
