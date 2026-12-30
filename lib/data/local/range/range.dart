import '../paint/types/paint_binder.dart';
import '../paint/types/paint_format.dart';
import '../paint/types/paint_type.dart';

class Range {
  const Range({
    required this.id,
    required this.name,
    required this.brandId,
    required this.format,
    required this.binder,
    required this.defaultType,
    this.discontinued,
    this.metallic,
    this.note,
  });

  final String id;
  final String name;
  final String brandId;
  final PaintFormat format;
  final PaintBinder binder;
  final PaintType defaultType;
  final bool? discontinued;
  final bool? metallic;
  final String? note;

  factory Range.fromMap(Map<String, dynamic> map) {
    return Range(
      id: map['id'] as String,
      name: map['name'] as String,
      brandId: map['brandId'] as String,
      format: PaintFormat.from(map['format'] as String),
      binder: PaintBinder.from(map['binder'] as String),
      defaultType: PaintType.from(map['defaultType'] as String),
      discontinued:
          map['discontinued'] == null ? null : map['discontinued'] == 1,
      metallic: map['metallic'] == null ? null : map['metallic'] == 1,
      note: map['note'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brandId': brandId,
      'format': format.name,
      'binder': binder.name,
      'defaultType': defaultType.name,
      'discontinued': discontinued == null ? null : (discontinued! ? 1 : 0),
      'metallic': metallic == null ? null : (metallic! ? 1 : 0),
      'note': note,
    };
  }
}
