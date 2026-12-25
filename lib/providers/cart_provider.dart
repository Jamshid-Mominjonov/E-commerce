import 'package:flutter/foundation.dart';

import '../data/models/models.dart';
import '../data/services/cart_service.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get total => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  CartProvider(this._service);

  final CartService _service;
  final Map<int, CartItem> _items = {};

  List<Cart> orders = [];
  bool ordersLoading = false;
  bool checkingOut = false;

  List<CartItem> get items => _items.values.toList();

  int get count => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get total => _items.values.fold(0, (sum, item) => sum + item.total);

  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  void add(Product product, [int quantity = 1]) {
    final current = quantityOf(product);
    _items[product.id] = CartItem(
      product: product,
      quantity: current + quantity,
    );
    notifyListeners();
  }

  void decrease(Product product) {
    final current = quantityOf(product);
    if (current <= 1) {
      _items.remove(product.id);
    } else {
      _items[product.id] = CartItem(product: product, quantity: current - 1);
    }
    notifyListeners();
  }

  void remove(Product product) {
    _items.remove(product.id);
    notifyListeners();
  }

  Future<Cart> checkout(int userId) async {
    checkingOut = true;
    notifyListeners();
    try {
      final cart = await _service.addCart(
        CartRequest(
          userId: userId,
          date: DateTime.now(),
          products: [
            for (final item in _items.values)
              CartProduct(
                productId: item.product.id,
                quantity: item.quantity,
              ),
          ],
        ),
      );
      _items.clear();
      orders = [cart, ...orders];
      return cart;
    } finally {
      checkingOut = false;
      notifyListeners();
    }
  }

  Future<void> loadOrders(int userId) async {
    ordersLoading = true;
    notifyListeners();
    try {
      orders = await _service.getUserCarts(userId);
    } catch (_) {
      orders = [];
    } finally {
      ordersLoading = false;
      notifyListeners();
    }
  }
}
