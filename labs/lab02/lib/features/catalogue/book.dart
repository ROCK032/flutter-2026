import 'book_edition.dart';

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.authors,
    this.year,
    this.edition,
  });

  final String id;
  final String title;
  final String authors;
  final int? year;
  final BookEdition? edition;

  Uri get link => Uri.https('openlibrary.org', '/works/$id');

  factory Book.fromJson(Map<String, Object?> json) {
    final key = json['key'];
    final title = json['title'];
    final authors = json['author_name'];
    final year = json['first_publish_year'];
    final editions = json['editions'];
    if (key is! String) throw const FormatException('key');
    if (title is! String) throw const FormatException('title');
    if (authors != null &&
        (authors is! List || authors.any((a) => a is! String))) {
      throw const FormatException('author_name');
    }
    if (year != null && year is! num) {
      throw const FormatException('first_publish_year');
    }
    final docs = editions is Map<String, Object?> ? editions['docs'] : null;
    final first = docs is List && docs.isNotEmpty ? docs.first : null;
    if (first != null && first is! Map<String, Object?>) {
      throw const FormatException('editions.docs');
    }
    return Book(
      id: key.split('/').last,
      title: title,
      authors: (authors as List?)?.join(', ') ?? '',
      year: (year as num?)?.toInt(),
      edition: first is Map<String, Object?>
          ? BookEdition.fromJson(first)
          : null,
    );
  }

  Book copyWith({String? title}) => Book(
    id: id,
    title: title ?? this.title,
    authors: authors,
    year: year,
    edition: edition,
  );

  Map<String, Object?> toJson() => {
    'key': '/works/$id',
    'title': title,
    'author_name': authors.isEmpty ? <String>[] : [authors],
    'first_publish_year': year,
    if (edition case final value?)
      'editions': {
        'docs': [value.toJson()],
      },
  };
}
