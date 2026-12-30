class PaintTag {
  const PaintTag({required this.paintId, required this.tag});

  final String paintId;
  final String tag;

  factory PaintTag.fromMap(Map<String, dynamic> map) {
    return PaintTag(
      paintId: map['paintId'] as String,
      tag: map['tag'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {'paintId': paintId, 'tag': tag};
  }
}
