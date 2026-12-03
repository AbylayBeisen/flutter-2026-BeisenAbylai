import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'user.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';

class UsersListScreen extends StatelessWidget {
  const UsersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final usersModel = context.watch<UsersModel>();
    final cityFilter = context.watch<SettingsModel>().city;
    final items = usersModel.filteredItems(cityFilter);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (usersModel.fromCache)
            MaterialBanner(
              content: const Text('Saved data · no connection'),
              leading: const Icon(Icons.cloud_off),
              actions: [
                TextButton(
                  onPressed: usersModel.loading
                      ? null
                      : () => context.read<UsersModel>().load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          Expanded(
            child: _buildBody(context, usersModel, items, cityFilter),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
      BuildContext context,
      UsersModel usersModel,
      List<User> items,
      String? cityFilter,
      ) {
    if (usersModel.loading && usersModel.allItems.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (usersModel.allItems.isEmpty && usersModel.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                usersModel.error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.read<UsersModel>().load(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Text(
          cityFilter == null ? 'No users found' : 'No users in $cityFilter',
        ),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final user = items[index];
        return ListTile(
          title: Text(user.name),
          subtitle: Text('${user.email} · ${user.city}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => UserDetailScreen(user: user),
              ),
            );
          },
        );
      },
    );
  }
}