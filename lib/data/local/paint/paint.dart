import 'types/paint_type.dart';

class Paint {
  const Paint({
    required this.id,
    required this.name,
    required this.rangeId,
    required this.type,
    required this.colorHex,
    this.code,
    this.discontinued = false,
    this.metallic = false,
    this.notes = '',
  });

  final String id;
  final String name;
  final String rangeId;
  final PaintType type;
  final String colorHex;
  final String? code;
  final bool discontinued;
  final bool metallic;
  final String notes;

  factory Paint.fromMap(Map<String, dynamic> map) {
    return Paint(
      id: map['id'] as String,
      name: map['name'] as String,
      rangeId: map['rangeId'] as String,
      type: PaintType.from(map['type'] as String),
      colorHex: map['colorHex'] as String,
      code: map['code'] as String?,
      discontinued: map['discontinued'] == 1,
      metallic: map['metallic'] == 1,
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rangeId': rangeId,
      'type': type.name,
      'colorHex': colorHex,
      'code': code,
      'discontinued': discontinued ? 1 : 0,
      'metallic': metallic ? 1 : 0,
      'notes': notes,
    };
  }

  Paint copyWith({String? notes}) {
    return Paint(
      id: id,
      name: name,
      rangeId: rangeId,
      type: type,
      colorHex: colorHex,
      code: code,
      discontinued: discontinued,
      metallic: metallic,
      notes: notes ?? this.notes,
    );
  }
}
