import '../catalogue/book.dart';
import 'shelf_entry.dart';

class ShelfBook {
  const ShelfBook(this.entry, this.book);
  final ShelfEntry entry;
  final Book? book;

  String get title => book?.title ?? entry.title;
  String get author => book?.authors ?? entry.author;
  int? get firstEditionYear => book?.year;
}
