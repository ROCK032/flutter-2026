class BookEdition {
  const BookEdition({required this.id, required this.title});

  final String id;
  final String title;

  factory BookEdition.fromJson(Map<String, Object?> json) {
    final id = json['key'];
    final title = json['title'];
    if (id is! String) throw const FormatException('editions.docs.key');
    if (title is! String) throw const FormatException('editions.docs.title');
    return BookEdition(id: id, title: title);
  }

  BookEdition copyWith({String? id, String? title}) =>
      BookEdition(id: id ?? this.id, title: title ?? this.title);

  Map<String, Object?> toJson() => {'key': id, 'title': title};
}
