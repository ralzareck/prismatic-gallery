class Brand {
  const Brand({
    required this.id,
    required this.name,
    required this.manufacturer,
    required this.country,
    required this.link,
    this.discontinued,
    this.note,
  });

  final String id;
  final String name;
  final String manufacturer;
  final String country;
  final String link;
  final bool? discontinued;
  final String? note;

  factory Brand.fromMap(Map<String, dynamic> map) {
    return Brand(
      id: map['id'] as String,
      name: map['name'] as String,
      manufacturer: map['manufacturer'] as String,
      country: map['country'] as String? ?? '',
      link: map['link'] as String? ?? '',
      discontinued:
          map['discontinued'] == null ? null : map['discontinued'] == 1,
      note: map['note'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'manufacturer': manufacturer,
      'country': country,
      'link': link,
      'discontinued': discontinued == null ? null : (discontinued! ? 1 : 0),
      'note': note,
    };
  }
}
