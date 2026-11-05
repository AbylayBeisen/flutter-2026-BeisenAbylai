import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/book.dart';
import 'models/cart.dart';
import 'cart_badge.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filteredBooks = books.where((b) {
      if (query.isNotEmpty && !b.title.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search books...',
            border: InputBorder.none,
          ),
        ),
        actions: const [
          CartBadge(),
        ],
      ),
      body: ListView.builder(
        itemCount: filteredBooks.length,
        itemBuilder: (context, index) {
          final book = filteredBooks[index];
          return Consumer<Cart>(
            builder: (context, cart, _) {
              final isInCart = cart.items.contains(book);
              return ListTile(
                title: Text(book.title),
                subtitle: Text('${book.author} · ${book.price} ₸'),
                trailing: isInCart
                    ? const Text('Added', style: TextStyle(color: Colors.grey))
                    : OutlinedButton(
                  onPressed: () {
                    final ok = context.read<Cart>().add(book);
                    if (ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Added')),
                      );
                    }
                  },
                  child: const Text('Add'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}