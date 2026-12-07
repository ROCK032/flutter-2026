import 'reading_status.dart';

class ShelfEntry {
  const ShelfEntry({
    this.id,
    required this.bookId,
    required this.title,
    required this.author,
    required this.pagesRead,
    required this.pageGoal,
    required this.status,
    required this.startedOn,
    required this.review,
  });

  final String? id;
  final String bookId;
  final String title;
  final String author;
  final int pagesRead;
  final int pageGoal;
  final ReadingStatus status;
  final DateTime? startedOn;
  final String review;

  double get progress =>
      pageGoal == 0 ? 0 : (pagesRead / pageGoal).clamp(0, 1).toDouble();

  factory ShelfEntry.fromJson(Map<String, Object?> json) {
    T read<T>(String field) {
      final value = json[field];
      if (value is! T) throw FormatException(field);
      return value;
    }

    final date = read<String?>('startedOn');
    final startedOn = date == null ? null : DateTime.tryParse(date);
    if (date != null && startedOn == null) {
      throw const FormatException('startedOn');
    }
    final statusName = read<String>('status');
    final status = ReadingStatus.values.asNameMap()[statusName];
    if (status == null) throw const FormatException('status');
    return ShelfEntry(
      id: json['id']?.toString(),
      bookId: read<String>('bookId'),
      title: read<String>('title'),
      author: read<String>('author'),
      pagesRead: read<num>('pagesRead').toInt(),
      pageGoal: read<num>('pageGoal').toInt(),
      status: status,
      startedOn: startedOn,
      review: read<String>('review'),
    );
  }

  ShelfEntry copyWith({String? id, int? pagesRead, ReadingStatus? status}) =>
      ShelfEntry(
        id: id ?? this.id,
        bookId: bookId,
        title: title,
        author: author,
        pagesRead: pagesRead ?? this.pagesRead,
        pageGoal: pageGoal,
        status: status ?? this.status,
        startedOn: startedOn,
        review: review,
      );

  Map<String, Object?> toJson() => {
    'id': ?id,
    'bookId': bookId,
    'title': title,
    'author': author,
    'pagesRead': pagesRead,
    'pageGoal': pageGoal,
    'status': status.name,
    'startedOn': startedOn?.toIso8601String(),
    'review': review,
  };
}
