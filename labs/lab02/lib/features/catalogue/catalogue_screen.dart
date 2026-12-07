import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/list_body.dart';
import '../../core/ui/route_names.dart';
import 'book.dart';
import 'book_screen.dart';
import 'catalogue_model.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  late final TextEditingController _search;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: context.read<CatalogueModel>().query);
  }

  void _searchNow(String query) {
    _delay?.cancel();
    unawaited(context.read<CatalogueModel>().load(query));
  }

  @override
  void dispose() {
    _delay?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: TextField(
            controller: _search,
            decoration: const InputDecoration(
              labelText: 'Search title or author',
              prefixIcon: Icon(Icons.search),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: _searchNow,
            onChanged: (value) {
              _delay?.cancel();
              _delay = Timer(
                const Duration(milliseconds: 700),
                () => _searchNow(value),
              );
            },
          ),
        ),
        if (model.cached && !model.loading && model.error == null)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text('Offline · Showing your last saved results'),
          ),
        Expanded(
          child: ResourceList(
            loading: model.loading,
            error: model.error,
            empty: model.books.isEmpty,
            emptyMessage: 'No books matched this search.',
            emptyLabel: 'Browse classics',
            onEmpty: () {
              _search.clear();
              _searchNow('');
            },
            refresh: model.load,
            data: _CatalogueResults(books: model.books),
          ),
        ),
      ],
    );
  }
}

class _CatalogueResults extends StatelessWidget {
  const _CatalogueResults({required this.books});
  final List<Book> books;

  void _open(BuildContext context, Book book) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          settings: const RouteSettings(name: RouteNames.book),
          builder: (context) => BookScreen(book: book),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, Book book) => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: const Icon(Icons.auto_stories_outlined),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: book.authors.isEmpty ? null : Text(book.authors, maxLines: 2),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _open(context, book),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const padding = EdgeInsets.fromLTRB(16, 0, 16, 16);
      const physics = AlwaysScrollableScrollPhysics();
      if (constraints.maxWidth >= 600) {
        return GridView.builder(
          padding: padding,
          physics: physics,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 390,
            mainAxisExtent: 110,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) => _tile(context, books[index]),
        );
      }
      return ListView.builder(
        padding: padding,
        physics: physics,
        itemCount: books.length,
        itemBuilder: (context, index) => _tile(context, books[index]),
      );
    },
  );
}
