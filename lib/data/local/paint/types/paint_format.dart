enum PaintFormat {
  brush('brush'),
  airbrush('airbrush'),
  spray('spray'),
  other('other');

  final String value;

  const PaintFormat(this.value);

  static PaintFormat from(String value) {
    return PaintFormat.values.firstWhere(
      (format) => format.value == value.toLowerCase(),
      orElse: () => PaintFormat.other,
    );
  }
}
