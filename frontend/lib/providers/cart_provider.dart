// lib/providers/cart_provider.dart

import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  List<CartItemModel> _items = [];
  double _total = 0;
  bool _isLoading = false;
  String? _error;

  List<CartItemModel> get items => _items;
  double get total => _total;
  int get itemCount => _items.length;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiService.getCart();
      _items = (res['data'] as List)
          .map((e) => CartItemModel.fromJson(e))
          .toList();
      _total = double.parse(res['total'].toString());
    } catch (_) {
      _items = [];
      _total = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addItem(int resourceId, int quantity) async {
    try {
      await ApiService.addToCart(resourceId, quantity);
      await fetchCart();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> removeItem(int cartItemId) async {
    await ApiService.removeFromCart(cartItemId);
    await fetchCart();
  }

  Future<bool> checkout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.checkout();
      _items = [];
      _total = 0;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _items = [];
    _total = 0;
    notifyListeners();
  }
}
