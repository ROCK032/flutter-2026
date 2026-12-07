import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'items_model.dart';

class ItemsWarmup extends StatelessWidget {
  const ItemsWarmup({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider(create: (_) => FakeItemsRepository()),
      ChangeNotifierProvider(
        create: (context) {
          final model = ItemsModel(context.read<FakeItemsRepository>());
          unawaited(model.load());
          return model;
        },
      ),
    ],
    child: const MaterialApp(home: ItemsScreen()),
  );
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ItemsModel>();
    final fake = context.read<FakeItemsRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('Repository states')),
      body: Column(
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final mode in DemoMode.values)
                ChoiceChip(
                  label: Text(mode.name),
                  selected: fake.mode == mode,
                  onSelected: model.state is ItemsLoading
                      ? null
                      : (_) {
                          fake.mode = mode;
                          unawaited(model.load());
                        },
                ),
            ],
          ),
          Expanded(
            child: switch (model.state) {
              ItemsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              ItemsError() => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load the list'),
                    FilledButton(
                      onPressed: model.load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              ItemsEmpty() => const Center(child: Text('No users yet')),
              ItemsData(:final items) => ListView(
                children: [
                  for (final item in items) ListTile(title: Text(item)),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}
