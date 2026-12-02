import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_tile.dart';
import 'widgets/users_empty_state.dart';
import 'widgets/users_error_view.dart';
import 'widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = model.items.isEmpty
        ? null
        : context.select<SettingsModel, String?>((settings) => settings.city);
    return Scaffold(
      appBar: UsersHeader(
        onCreate: model.loading
            ? null
            : () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const NewUserScreen(),
                  ),
                );
              },
        onSettings: () async {
          await Navigator.of(context).push<void>(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          );
        },
      ),
      body: Column(
        children: [
          if (model.fromCache && model.error == null)
            OfflineBanner(onRetry: model.loading ? null : model.load),
          Expanded(child: _buildBody(model, city)),
        ],
      ),
    );
  }

  Widget _buildBody(UsersModel model, String? city) {
    final items = city == null
        ? model.items
        : model.items.where((user) => user.address.city == city).toList();
    if (model.loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = model.error;
    if (error != null) {
      return UsersErrorView(error: error, onRetry: model.load);
    }
    if (model.items.isEmpty) {
      return const UsersEmptyState();
    }
    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) => UserTile(user: items[index]),
      ),
    );
  }
}
