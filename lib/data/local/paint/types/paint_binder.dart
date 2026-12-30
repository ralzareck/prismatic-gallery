enum PaintBinder {
  acrylic('acrylic'),
  lacquer('lacquer'),
  alcohol('alcohol'),
  enamel('enamel'),
  oil('oil'),
  other('other');

  final String value;

  const PaintBinder(this.value);

  static PaintBinder from(String value) {
    return PaintBinder.values.firstWhere(
      (binder) => binder.value == value.toLowerCase(),
      orElse: () => PaintBinder.other,
    );
  }
}
