import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/api_problem.dart';
import 'shelf_model.dart';

class ReadingSummaryScreen extends StatelessWidget {
  const ReadingSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shelf = context.watch<ShelfModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Reading summary')),
      body: _body(shelf),
    );
  }

  Widget _body(ShelfModel shelf) {
    if (shelf.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = shelf.error;
    if (error != null) {
      return ApiProblem(error, onRetry: shelf.load);
    }

    final summary = shelf.readingSummary;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _stat('Want to read', summary.planned, Icons.bookmark_outline),
        _stat('Reading now', summary.reading, Icons.auto_stories_outlined),
        _stat('Finished books', summary.finished, Icons.check_circle_outline),
        _stat('Pages read', summary.pagesRead, Icons.menu_book_outlined),
      ],
    );
  }

  Widget _stat(String label, int value, IconData icon) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: Text('$value'),
  );
}
