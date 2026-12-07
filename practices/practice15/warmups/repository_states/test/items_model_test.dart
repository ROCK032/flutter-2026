import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:repository_warmup/items_model.dart';

class ControlledRepository implements ItemsRepository {
  final requests = <Completer<List<String>>>[];

  @override
  Future<List<String>> load() {
    final request = Completer<List<String>>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  test('error can be retried into data and then empty', () async {
    final repository = ControlledRepository();
    final model = ItemsModel(repository);
    addTearDown(model.dispose);

    final first = model.load();
    expect(model.state, isA<ItemsLoading>());
    repository.requests.last.completeError(const RepositoryFailure());
    await first;
    expect(model.state, isA<ItemsError>());

    final retry = model.load();
    repository.requests.last.complete(['Ava']);
    await retry;
    expect((model.state as ItemsData).items, ['Ava']);

    final empty = model.load();
    repository.requests.last.complete([]);
    await empty;
    expect(model.state, isA<ItemsEmpty>());
  });

  test('a late repository result does not notify after dispose', () async {
    final repository = ControlledRepository();
    final model = ItemsModel(repository);
    var notifications = 0;
    model.addListener(() => notifications++);
    final pending = model.load();
    expect(notifications, 1);
    model.dispose();
    repository.requests.single.complete(['Ava']);
    await pending;
    expect(notifications, 1);
  });
}
