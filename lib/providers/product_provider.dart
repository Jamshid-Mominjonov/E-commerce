import 'package:flutter/foundation.dart';

import '../data/models/product.dart';
import '../data/services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._service);

  final ProductService _service;

  List<Product> _products = [];
  List<String> categories = [];
  String? category;
  String query = '';
  SortOrder sort = SortOrder.asc;
  bool loading = false;
  String? error;

  List<Product> get products {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return _products;
    return _products
        .where((p) => p.title.toLowerCase().contains(text))
        .toList();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        category == null
            ? _service.getProducts(sort: sort)
            : _service.getByCategory(category!),
        if (categories.isEmpty) _service.getCategories(),
      ]);
      _products = results[0] as List<Product>;
      if (sort == SortOrder.desc && category != null) {
        _products = _products.reversed.toList();
      }
      if (results.length > 1) categories = results[1] as List<String>;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> selectCategory(String? value) {
    category = value;
    return load();
  }

  Future<void> toggleSort() {
    sort = sort == SortOrder.asc ? SortOrder.desc : SortOrder.asc;
    return load();
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }

  Future<Product> getProduct(int id) => _service.getProduct(id);

  Product? cached(int id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }
}
