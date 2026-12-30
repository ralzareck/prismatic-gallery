class Barcode {
  const Barcode({required this.value, required this.paintId});

  final String value;
  final String paintId;

  factory Barcode.fromMap(Map<String, dynamic> map) {
    return Barcode(
      value: map['value'] as String,
      paintId: map['paintId'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {'value': value, 'paintId': paintId};
  }
}
