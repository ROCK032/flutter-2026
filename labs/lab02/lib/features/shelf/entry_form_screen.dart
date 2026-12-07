import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/api_problem.dart';
import '../catalogue/book.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({required this.book, super.key}) : entry = null;
  const EntryFormScreen.edit({required ShelfEntry this.entry, super.key})
    : book = null;

  final Book? book;
  final ShelfEntry? entry;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _pages;
  late final TextEditingController _goal;
  late final TextEditingController _review;
  late ReadingStatus _status;
  DateTime? _date;
  bool _dirty = false;
  bool _busy = false;
  bool _canExit = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _pages = TextEditingController(text: entry?.pagesRead.toString() ?? '0');
    _goal = TextEditingController(text: entry?.pageGoal.toString() ?? '');
    _review = TextEditingController(text: entry?.review ?? '');
    _status = entry?.status ?? ReadingStatus.planned;
    _date = entry?.startedOn;
  }

  @override
  void dispose() {
    _pages.dispose();
    _goal.dispose();
    _review.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 1),
      initialDate: _date ?? now,
    );
    if (picked != null && mounted) {
      setState(() {
        _date = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _confirmExit() async {
    if (_busy) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Discard your changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) await _exit();
  }

  Future<void> _exit([ShelfEntry? saved]) async {
    setState(() => _canExit = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(saved);
  }

  Future<void> _save() async {
    if (_busy || _form.currentState?.validate() != true) return;
    final entry = widget.entry;
    final book = widget.book;
    final bookId = entry?.bookId ?? book?.id;
    final title = entry?.title ?? book?.title;
    if (bookId == null || title == null) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await context.read<ShelfModel>().save(
        ShelfEntry(
          id: entry?.id,
          bookId: bookId,
          title: title,
          author: entry?.author ?? book?.authors ?? '',
          pagesRead: int.parse(_pages.text.trim()),
          pageGoal: int.parse(_goal.text.trim()),
          status: _status,
          startedOn: _date,
          review: _review.text.trim(),
        ),
      );
      if (mounted) await _exit(saved);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = apiMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _pagesError(String? value) {
    final pages = int.tryParse(value?.trim() ?? '');
    if (pages == null || pages < 0) return 'Enter zero or more pages.';
    final goal = int.tryParse(_goal.text.trim());
    if (goal != null && goal > 0 && pages > goal) {
      return 'Pages read cannot exceed the goal.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => PopScope<ShelfEntry>(
    canPop: _canExit || (!_dirty && !_busy),
    onPopInvokedWithResult: (didPop, result) async {
      if (!didPop) await _confirmExit();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.entry == null ? 'Add to shelf' : 'Edit reading progress',
        ),
      ),
      body: Form(
        key: _form,
        onChanged: () => setState(() => _dirty = true),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Text(
              widget.entry?.title ?? widget.book?.title ?? '',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ..._fields(context),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    ),
  );

  List<Widget> _fields(BuildContext context) {
    final date = _date;
    return [
      DropdownButtonFormField<ReadingStatus>(
        initialValue: _status,
        decoration: const InputDecoration(labelText: 'Status'),
        items: [
          for (final value in ReadingStatus.values)
            DropdownMenuItem(value: value, child: Text(value.label)),
        ],
        onChanged: _busy
            ? null
            : (value) {
                if (value != null) _status = value;
              },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _goal,
        enabled: !_busy,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Page goal'),
        validator: (value) => (int.tryParse(value?.trim() ?? '') ?? 0) > 0
            ? null
            : 'Enter a positive page goal.',
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _pages,
        enabled: !_busy,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Pages read'),
        validator: _pagesError,
      ),
      const SizedBox(height: 8),
      ListTile(
        enabled: !_busy,
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.calendar_today_outlined),
        title: Text(
          date == null
              ? 'Choose start date'
              : MaterialLocalizations.of(context).formatShortDate(date),
        ),
        onTap: _chooseDate,
      ),
      TextFormField(
        controller: _review,
        enabled: !_busy,
        maxLines: 3,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Reading notes'),
      ),
      const SizedBox(height: 16),
    ];
  }
}
