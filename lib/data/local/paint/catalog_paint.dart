import 'paint.dart';

class CatalogPaint {
  const CatalogPaint({
    required this.paint,
    required this.quantity,
    required this.brandName,
    required this.rangeName,
  });

  final Paint paint;
  final int quantity;
  final String brandName;
  final String rangeName;

  factory CatalogPaint.fromMap(Map<String, dynamic> map) {
    return CatalogPaint(
      paint: Paint.fromMap(map),
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      brandName: map['brandName'] as String,
      rangeName: map['rangeName'] as String,
    );
  }
}
