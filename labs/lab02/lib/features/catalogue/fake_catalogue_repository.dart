import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_edition.dart';
import 'catalogue_repository.dart';
import 'catalogue_result.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  const FakeCatalogueRepository({this.error});
  final ApiException? error;

  static const books = [
    Book(
      id: 'OL27482W',
      title: 'The Hobbit',
      authors: 'J. R. R. Tolkien',
      year: 1937,
      edition: BookEdition(id: '/books/OL7603271M', title: 'The Hobbit'),
    ),
    Book(
      id: 'OL166894W',
      title: 'Crime and Punishment',
      authors: 'Fyodor Dostoevsky',
      year: 1866,
      edition: BookEdition(
        id: '/books/OL37239326M',
        title: 'Crime and Punishment',
      ),
    ),
    Book(
      id: 'OL82563W',
      title: 'Pride and Prejudice',
      authors: 'Jane Austen',
      year: 1813,
    ),
  ];

  @override
  Future<CatalogueResult> search(String query) async {
    if (error case final failure?) throw failure;
    final term = query.toLowerCase();
    return CatalogueResult(
      books
          .where((book) {
            return book.title.toLowerCase().contains(term) ||
                book.authors.toLowerCase().contains(term);
          })
          .toList(growable: false),
    );
  }
}
