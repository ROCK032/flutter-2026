import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CounterModel extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();
  }
}

class CounterWarmup extends StatelessWidget {
  const CounterWarmup({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => CounterModel(),
    child: const MaterialApp(home: CounterScreen()),
  );
}

class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key, this.second = false});
  final bool second;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;
    return Scaffold(
      appBar: AppBar(title: Text(second ? 'Second screen' : 'Shared counter')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Count: $count'),
            FilledButton(
              key: const Key('increment'),
              onPressed: () => context.read<CounterModel>().increment(),
              child: const Text('Add one'),
            ),
            if (!second)
              OutlinedButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => const CounterScreen(second: true),
                  ),
                ),
                child: const Text('Open second screen'),
              ),
          ],
        ),
      ),
    );
  }
}
