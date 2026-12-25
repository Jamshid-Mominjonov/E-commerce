import 'package:e_commerce/data/models/product.dart';
import 'package:e_commerce/providers/product_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const products = [
    Product(
      id: 1,
      title: 'Backpack',
      price: 109.95,
      category: "men's clothing",
      rating: Rating(rate: 3.9, count: 120),
    ),
    Product(
      id: 2,
      title: 'T-Shirt',
      price: 22.3,
      category: "men's clothing",
      rating: Rating(rate: 4.1, count: 259),
    ),
    Product(
      id: 9,
      title: 'Hard Drive',
      price: 64,
      category: 'electronics',
      rating: Rating(rate: 3.3, count: 203),
    ),
  ];

  List<int> ids(ProductFilter filter) =>
      filter.apply(products).map((p) => p.id).toList();

  test('Title search is case-insensitive', () {
    expect(ids(const ProductFilter(query: 'shirt')), [2]);
  });

  test('Price range and rating', () {
    expect(ids(const ProductFilter(minPrice: 30, maxPrice: 100)), [9]);
    expect(ids(const ProductFilter(minRating: 4)), [2]);
  });

  test('Sorting', () {
    expect(ids(const ProductFilter(sort: ProductSort.priceLow)), [2, 9, 1]);
    expect(ids(const ProductFilter(sort: ProductSort.priceHigh)), [1, 9, 2]);
    expect(ids(const ProductFilter(sort: ProductSort.rating)), [2, 1, 9]);
    expect(ids(const ProductFilter(sort: ProductSort.newest)), [9, 2, 1]);
  });

  test('isActive ignores the search text', () {
    expect(const ProductFilter(query: 'x').isActive, isFalse);
    expect(const ProductFilter(sort: ProductSort.rating).isActive, isTrue);
  });
}
