import 'book.dart';

class CatalogueResult {
  const CatalogueResult(this.books, {this.cached = false});

  final List<Book> books;
  final bool cached;
}
