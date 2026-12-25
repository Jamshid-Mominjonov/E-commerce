import 'package:flutter/foundation.dart';

import '../data/models/product.dart';
import '../data/services/product_service.dart';

enum ProductSort { none, priceLow, priceHigh, rating, newest }

class ProductFilter {
  const ProductFilter({
    this.query = '',
    this.minPrice,
    this.maxPrice,
    this.minRating = 0,
    this.sort = ProductSort.none,
  });

  final String query;
  final double? minPrice;
  final double? maxPrice;
  final double minRating;
  final ProductSort sort;

  bool get isActive =>
      minPrice != null ||
      maxPrice != null ||
      minRating > 0 ||
      sort != ProductSort.none;

  ProductFilter copyWith({
    String? query,
    double? Function()? minPrice,
    double? Function()? maxPrice,
    double? minRating,
    ProductSort? sort,
  }) {
    return ProductFilter(
      query: query ?? this.query,
      minPrice: minPrice != null ? minPrice() : this.minPrice,
      maxPrice: maxPrice != null ? maxPrice() : this.maxPrice,
      minRating: minRating ?? this.minRating,
      sort: sort ?? this.sort,
    );
  }

  List<Product> apply(List<Product> source) {
    final text = query.trim().toLowerCase();
    final result = source.where((p) {
      if (text.isNotEmpty && !p.title.toLowerCase().contains(text)) {
        return false;
      }
      if (minPrice != null && p.price < minPrice!) return false;
      if (maxPrice != null && p.price > maxPrice!) return false;
      return p.rating.rate >= minRating;
    }).toList();
    switch (sort) {
      case ProductSort.none:
        break;
      case ProductSort.priceLow:
        result.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceHigh:
        result.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.rating:
        result.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
      case ProductSort.newest:
        result.sort((a, b) => b.id.compareTo(a.id));
    }
    return result;
  }
}

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._service);

  final ProductService _service;
  final Map<String, List<Product>> _byCategory = {};

  List<Product> _all = [];
  List<String> categories = [];
  String? category;
  ProductFilter filter = const ProductFilter();
  bool loading = false;
  String? error;

  List<Product> get all => _all;

  double get highestPrice => _all.isEmpty
      ? 1000
      : _all.map((p) => p.price).reduce((a, b) => a > b ? a : b).ceilToDouble();

  List<Product> get products {
    final source = category == null ? _all : _byCategory[category] ?? [];
    return filter.apply(source);
  }

  List<Product> productsIn(String name) => _byCategory[name] ?? [];

  Product? byId(int id) {
    for (final p in _all) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.getProducts(),
        _service.getCategories(),
      ]);
      _all = results[0] as List<Product>;
      categories = results[1] as List<String>;
      _byCategory.clear();
      for (final p in _all) {
        _byCategory.putIfAbsent(p.category, () => []).add(p);
      }
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<List<Product>> loadCategory(String name) async {
    final products = await _service.getByCategory(name);
    _byCategory[name] = products;
    notifyListeners();
    return products;
  }

  Future<void> selectCategory(String? name) async {
    category = name;
    notifyListeners();
    if (name == null) return;
    try {
      await loadCategory(name);
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  void search(String value) {
    filter = filter.copyWith(query: value);
    notifyListeners();
  }

  void applyFilter(ProductFilter value) {
    filter = value.copyWith(query: filter.query);
    notifyListeners();
  }

  void resetFilter() {
    filter = ProductFilter(query: filter.query);
    notifyListeners();
  }

  Future<Product> getProduct(int id) => _service.getProduct(id);
}
