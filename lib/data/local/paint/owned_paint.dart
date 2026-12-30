class OwnedPaint {
  const OwnedPaint({required this.id, this.quantity = 0});

  final String id;
  final int quantity;

  Map<String, dynamic> toMap() {
    return {'id': id, 'quantity': quantity};
  }
}
