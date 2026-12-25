import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/models.dart';
import '../data/services/cart_service.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get total => product.price * quantity;
}

class ShippingAddress {
  const ShippingAddress({
    required this.country,
    required this.city,
    required this.postcode,
    required this.street,
  });

  final String country;
  final String city;
  final String postcode;
  final String street;

  @override
  String toString() => '$street, $postcode $city, $country';
}

enum PaymentType { paypal, mastercard, visa }

class PaymentInfo {
  const PaymentInfo({
    required this.type,
    required this.holder,
    required this.last4,
  });

  final PaymentType type;
  final String holder;
  final String last4;

  String get label => switch (type) {
    PaymentType.paypal => 'PayPal',
    PaymentType.mastercard => 'Mastercard',
    PaymentType.visa => 'Visa',
  };
}

class OrderDetails {
  const OrderDetails({required this.cart, required this.items});

  final Cart cart;
  final List<CartItem> items;

  double get total => items.fold(0, (sum, item) => sum + item.total);
}

typedef ProductLookup = Future<Product> Function(int id);

class CartProvider extends ChangeNotifier {
  CartProvider(
    this._service, {
    required ProductLookup lookup,
    this.syncDelay = const Duration(milliseconds: 600),
  }) : _lookup = lookup;

  final CartService _service;
  final ProductLookup _lookup;
  final Duration syncDelay;
  final Map<int, CartItem> _items = {};
  Timer? _debounce;

  int? userId;
  int? serverCartId;
  bool syncing = false;
  String? syncError;
  DateTime? lastSynced;
  List<Cart> orders = [];
  ShippingAddress? address;
  PaymentInfo? payment;
  bool ordersLoading = false;
  bool checkingOut = false;

  List<CartItem> get items => _items.values.toList();

  int get count => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get total => _items.values.fold(0, (sum, item) => sum + item.total);

  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  List<CartProduct> get _payload => [
    for (final item in _items.values)
      CartProduct(productId: item.product.id, quantity: item.quantity),
  ];

  Future<List<CartItem>> _resolve(List<CartProduct> products) async {
    final resolved = await Future.wait(
      products.map((p) async {
        try {
          return CartItem(product: await _lookup(p.productId), quantity: p.quantity);
        } catch (_) {
          return null;
        }
      }),
    );
    return resolved.whereType<CartItem>().toList();
  }

  Future<void> attach(int id) async {
    if (userId == id) return;
    userId = id;
    await restoreFromServer();
  }

  void detach() {
    _debounce?.cancel();
    userId = null;
    serverCartId = null;
    syncError = null;
    lastSynced = null;
    orders = [];
    _items.clear();
    notifyListeners();
  }

  Future<void> restoreFromServer() async {
    final id = userId;
    if (id == null) return;
    syncing = true;
    syncError = null;
    notifyListeners();
    try {
      final carts = await _service.getUserCarts(id);
      if (carts.isNotEmpty) {
        carts.sort((a, b) {
          final byDate = (a.date ?? DateTime(0)).compareTo(b.date ?? DateTime(0));
          return byDate != 0 ? byDate : a.id.compareTo(b.id);
        });
        final latest = carts.last;
        serverCartId = latest.id;
        if (_items.isEmpty) {
          for (final item in await _resolve(latest.products)) {
            _items[item.product.id] = item;
          }
        } else {
          _schedulePush();
        }
      } else if (_items.isNotEmpty) {
        _schedulePush();
      }
      lastSynced = DateTime.now();
    } catch (e) {
      syncError = e.toString();
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  void _changed() {
    notifyListeners();
    _schedulePush();
  }

  void _schedulePush() {
    if (userId == null) return;
    _debounce?.cancel();
    _debounce = Timer(syncDelay, push);
  }

  Future<void> push() async {
    final id = userId;
    if (id == null) return;
    syncing = true;
    syncError = null;
    notifyListeners();
    try {
      final cartId = serverCartId;
      if (_items.isEmpty) {
        if (cartId != null) await _service.deleteCart(cartId);
        serverCartId = null;
      } else {
        final request = CartRequest(
          userId: id,
          date: DateTime.now(),
          products: _payload,
        );
        if (cartId == null) {
          serverCartId = (await _service.addCart(request)).id;
        } else {
          await _service.updateCart(cartId, request);
        }
      }
      lastSynced = DateTime.now();
    } catch (e) {
      syncError = e.toString();
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  void add(Product product, [int quantity = 1]) {
    _items[product.id] = CartItem(
      product: product,
      quantity: quantityOf(product) + quantity,
    );
    _changed();
  }

  void decrease(Product product) {
    final current = quantityOf(product);
    if (current <= 1) {
      _items.remove(product.id);
    } else {
      _items[product.id] = CartItem(product: product, quantity: current - 1);
    }
    _changed();
  }

  void remove(Product product) {
    _items.remove(product.id);
    _changed();
  }

  void clear() {
    _items.clear();
    _changed();
  }

  void setAddress(ShippingAddress value) {
    address = value;
    notifyListeners();
  }

  void setPayment(PaymentInfo value) {
    payment = value;
    notifyListeners();
  }

  Future<Cart> checkout(int userId) async {
    _debounce?.cancel();
    checkingOut = true;
    notifyListeners();
    try {
      final order = await _service.addCart(
        CartRequest(userId: userId, date: DateTime.now(), products: _payload),
      );
      final activeId = serverCartId;
      if (activeId != null && activeId != order.id) {
        try {
          await _service.deleteCart(activeId);
        } catch (_) {}
      }
      serverCartId = null;
      _items.clear();
      orders = [order, ...orders];
      return order;
    } finally {
      checkingOut = false;
      notifyListeners();
    }
  }

  Future<void> loadOrders(int userId) async {
    ordersLoading = true;
    notifyListeners();
    try {
      orders = await _service.getUserCarts(userId)
        ..sort((a, b) => b.id.compareTo(a.id));
    } catch (_) {
      orders = [];
    } finally {
      ordersLoading = false;
      notifyListeners();
    }
  }

  Future<OrderDetails> orderDetails(Cart summary) async {
    Cart cart;
    try {
      cart = await _service.getCart(summary.id);
    } catch (_) {
      cart = summary;
    }
    return OrderDetails(cart: cart, items: await _resolve(cart.products));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
