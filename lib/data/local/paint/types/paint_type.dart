enum PaintType {
  primer('primer'),
  opaque('opaque'),
  contrast('contrast'),
  wash('wash'),
  varnish('varnish'),
  technical('technical'),
  other('other');

  final String value;

  const PaintType(this.value);

  static PaintType from(String value) {
    return PaintType.values.firstWhere(
      (type) => type.value == value.toLowerCase(),
      orElse: () => PaintType.other,
    );
  }
}
