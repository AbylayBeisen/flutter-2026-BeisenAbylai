import 'package:flutter/foundation.dart';
import 'book.dart';

class Cart extends ChangeNotifier {
  final Map<Book, int> _qty = {};

  List<Book> get items => List.unmodifiable(_qty.keys);

  int get count => _qty.length;

  int get total {
    int sum = 0;
    _qty.forEach((book, qty) {
      sum += book.price * qty;
    });
    return sum;
  }

  int qtyOf(Book b) => _qty[b] ?? 0;

  bool add(Book b) {
    if (_qty.containsKey(b)) {
      return false;
    }
    _qty[b] = 1;
    notifyListeners();
    return true;
  }

  void remove(Book b) {
    if (_qty.containsKey(b)) {
      _qty.remove(b);
      notifyListeners();
    }
  }

  void increment(Book b) {
    if (_qty.containsKey(b)) {
      _qty[b] = (_qty[b] ?? 1) + 1;
      notifyListeners();
    }
  }

  void decrement(Book b) {
    if (_qty.containsKey(b)) {
      if (_qty[b]! > 1) {
        _qty[b] = _qty[b]! - 1;
      } else {
        _qty.remove(b);
      }
      notifyListeners();
    }
  }

  void clear() {
    _qty.clear();
    notifyListeners();
  }
}