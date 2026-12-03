import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_exception.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/empty_view.dart';
import 'users_model.dart';
import 'user.dart';
import 'user_detail_screen.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();

    if (m.loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Users')),
        body: const LoadingView(),
      );
    }

    Widget body;
    switch (m.error) {
      case null:
        if (m.items.isEmpty) {
          body = const EmptyView();
        } else {
          body = RefreshIndicator(
            onRefresh: m.load,
            child: ListView.separated(
              itemCount: m.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final user = m.items[index];
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text(user.address.city),
                  trailing: Text(user.email),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserDetailScreen(user: user),
                      ),
                    );
                  },
                );
              },
            ),
          );
        }
      case NoConnectionException():
        body = ErrorView(onRetry: m.load);
      case NotFoundException() || UnauthorizedException():
        body = Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Access or Resource Error'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: m.load, child: const Text('Retry')),
            ],
          ),
        );
      case ServerException(:final status):
        body = Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Server Error: $status'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: m.load, child: const Text('Retry')),
            ],
          ),
        );
      case BadResponseException():
        body = const Center(child: Text('Generic Error (Bad Response)'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: m.saving
                ? null
                : () async {
              final newUser = User(
                id: 0,
                name: 'New User',
                username: 'newuser',
                email: 'new@example.com',
                phone: '123-456',
                address: const Address(
                  street: 'Street',
                  suite: 'Suite',
                  city: 'City',
                  zipcode: '12345',
                  geo: Geo(lat: 0, lng: 0),
                ),
                company: (name: 'Company', catchPhrase: 'Phrase'),
              );
              try {
                await m.createUser(newUser);
              } on ApiException catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to create: $e')),
                );
              }
            },
          ),
        ],
      ),
      body: body,
    );
  }
}