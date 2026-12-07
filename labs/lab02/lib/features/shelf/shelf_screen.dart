import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/api_problem.dart';
import '../../core/ui/list_body.dart';
import '../../core/ui/route_names.dart';
import '../catalogue/book.dart';
import '../catalogue/catalogue_model.dart';
import 'entry_form_screen.dart';
import 'shelf_book.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({required this.openCatalogue, super.key});
  final VoidCallback openCatalogue;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ShelfModel>();
    final books = context.select<CatalogueModel, List<Book>>(
      (model) => model.books,
    );
    final shelf = model.combine(books);
    return ResourceList(
      loading: model.loading,
      error: model.error,
      empty: shelf.isEmpty,
      emptyMessage: 'Your shelf is empty. Choose a book to start tracking.',
      emptyLabel: 'Browse books',
      onEmpty: openCatalogue,
      refresh: model.load,
      data: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 415,
                mainAxisExtent: 158,
              ),
              itemCount: shelf.length,
              itemBuilder: (context, index) => _ShelfCard(item: shelf[index]),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: shelf.length,
            itemBuilder: (context, index) => _ShelfCard(item: shelf[index]),
          );
        },
      ),
    );
  }
}

class _ShelfCard extends StatefulWidget {
  const _ShelfCard({required this.item});
  final ShelfBook item;

  @override
  State<_ShelfCard> createState() => _ShelfCardState();
}

class _ShelfCardState extends State<_ShelfCard> {
  bool _busy = false;

  Future<void> _delete() async {
    final id = widget.item.entry.id;
    if (_busy || id == null) return;
    final model = context.read<ShelfModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Remove book from your shelf?'),
        content: Text(widget.item.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await model.delete(id);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final entry = item.entry;
    final year = item.firstEditionYear;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                [
                  if (item.author.isNotEmpty) item.author,
                  if (year != null) '$year',
                  entry.status.label,
                ].join(' · '),
              ),
              onTap: _busy
                  ? null
                  : () async {
                      await Navigator.of(context).push<ShelfEntry>(
                        MaterialPageRoute(
                          settings: const RouteSettings(name: RouteNames.form),
                          builder: (context) =>
                              EntryFormScreen.edit(entry: entry),
                        ),
                      );
                    },
              trailing: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      onPressed: _delete,
                      tooltip: 'Remove book',
                      icon: const Icon(Icons.delete_outline),
                    ),
            ),
            LinearProgressIndicator(value: entry.progress),
            const SizedBox(height: 6),
            Text('${entry.pagesRead} of ${entry.pageGoal} pages'),
          ],
        ),
      ),
    );
  }
}
