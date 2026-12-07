import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ui/route_names.dart';
import '../shelf/entry_form_screen.dart';
import '../shelf/shelf_entry.dart';
import '../shelf/shelf_model.dart';
import 'book.dart';

class BookScreen extends StatelessWidget {
  const BookScreen({required this.book, super.key});
  final Book book;

  Future<void> _openSource(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(book.link, mode: LaunchMode.externalApplication);
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Open Library.')),
      );
    }
  }

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.of(context).push<ShelfEntry>(
      MaterialPageRoute(
        settings: const RouteSettings(name: RouteNames.form),
        builder: (context) => EntryFormScreen(book: book),
      ),
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved to your shelf.')));
  }

  @override
  Widget build(BuildContext context) {
    final onShelf = context.select<ShelfModel, bool>(
      (model) => model.entries.any((entry) => entry.bookId == book.id),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Book details')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.auto_stories_outlined, size: 48),
          const SizedBox(height: 20),
          Text(book.title, style: Theme.of(context).textTheme.headlineMedium),
          if (book.authors.isNotEmpty) Text(book.authors),
          if (book.year case final year?) Text('First published $year'),
          if (book.edition case final edition?)
            Text('Edition · ${edition.title}'),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onShelf ? null : () => _add(context),
            icon: const Icon(Icons.bookmark_add_outlined),
            label: Text(onShelf ? 'Already on your shelf' : 'Add to my shelf'),
          ),
          OutlinedButton(
            onPressed: () => _openSource(context),
            child: const Text('Open in Open Library'),
          ),
        ],
      ),
    );
  }
}
