import 'package:flutter/foundation.dart';
import '../models/product.dart';

class Cart extends ChangeNotifier {
  final Map<String, ({Product p, int qty})> _items = {};
  List<({Product p, int qty})> get items => _items.values.toList();
  int get count => _items.values.fold(0, (a, b) => a + b.qty);
  double get total => _items.values.fold(0.0, (a, b) => a + b.p.price * b.qty);

  int qtyOf(String id) => _items[id]?.qty ?? 0;

  void add(Product p) {
    final cur = _items[p.id]?.qty ?? 0;
    if (cur >= p.stock) return;
    _items[p.id] = (p: p, qty: cur + 1);
    notifyListeners();
  }

  void remove(Product p) {
    final cur = _items[p.id]?.qty ?? 0;
    if (cur <= 1) { _items.remove(p.id); } else { _items[p.id] = (p: p, qty: cur - 1); }
    notifyListeners();
  }

  void clear() { _items.clear(); notifyListeners(); }
}
