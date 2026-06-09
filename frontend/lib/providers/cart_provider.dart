import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  final List<CartItemModel> _items = [];

  List<CartItemModel> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

  bool get isEmpty => _items.isEmpty;

  // ── Add item ───────────────────────────────────────────────────────────────
  void addItem(CartItemModel newItem) {
    final existingIndex =
        _items.indexWhere((i) => i.itemId == newItem.itemId && i.itemType == newItem.itemType);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += newItem.quantity;
    } else {
      _items.add(newItem);
    }
    notifyListeners();
  }

  // ── Remove item ────────────────────────────────────────────────────────────
  void removeItem(String itemId, String itemType) {
    _items.removeWhere((i) => i.itemId == itemId && i.itemType == itemType);
    notifyListeners();
  }

  // ── Update quantity ────────────────────────────────────────────────────────
  void updateQuantity(String itemId, String itemType, int quantity) {
    final index =
        _items.indexWhere((i) => i.itemId == itemId && i.itemType == itemType);
    if (index < 0) return;

    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].quantity = quantity;
    }
    notifyListeners();
  }

  // ── Increment / decrement ──────────────────────────────────────────────────
  void increment(String itemId, String itemType) {
    updateQuantity(itemId, itemType,
        (_items.firstWhere((i) => i.itemId == itemId && i.itemType == itemType).quantity) + 1);
  }

  void decrement(String itemId, String itemType) {
    final item = _items.firstWhere(
        (i) => i.itemId == itemId && i.itemType == itemType,
        orElse: () => CartItemModel(
            itemId: '', itemType: '', name: '', image: '', unitPrice: 0));
    if (item.itemId.isEmpty) return;
    updateQuantity(itemId, itemType, item.quantity - 1);
  }

  // ── Clear all ──────────────────────────────────────────────────────────────
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // ── Serialize for order API ────────────────────────────────────────────────
  List<Map<String, dynamic>> toOrderPayload() =>
      _items.map((item) => item.toOrderJson()).toList();

  // ── Check if item exists in cart ───────────────────────────────────────────
  bool containsItem(String itemId, String itemType) =>
      _items.any((i) => i.itemId == itemId && i.itemType == itemType);

  int getQuantity(String itemId, String itemType) {
    try {
      return _items
          .firstWhere((i) => i.itemId == itemId && i.itemType == itemType)
          .quantity;
    } catch (_) {
      return 0;
    }
  }
}