import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/product.dart';

enum SortOrder { asc, desc }

class ProductService {
  const ProductService(this._client);

  final DioClient _client;

  List<Product> _list(List<dynamic> data) =>
      data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();

  Future<List<Product>> getProducts({int? limit, SortOrder? sort}) async {
    final data = await _client.get<List<dynamic>>(
      ApiConstants.products,
      query: {'limit': ?limit, 'sort': ?sort?.name},
    );
    return _list(data);
  }

  Future<Product> getProduct(int id) async =>
      Product.fromJson(await _client.get(ApiConstants.product(id)));

  Future<List<String>> getCategories() async {
    final data = await _client.get<List<dynamic>>(ApiConstants.categories);
    return data.cast<String>();
  }

  Future<List<Product>> getByCategory(String category) async =>
      _list(await _client.get<List<dynamic>>(ApiConstants.category(category)));

  Future<Product> addProduct(ProductRequest request) async => Product.fromJson(
    await _client.post(ApiConstants.products, request.toJson()),
  );

  Future<Product> updateProduct(int id, ProductRequest request) async =>
      Product.fromJson(
        await _client.put(ApiConstants.product(id), request.toJson()),
      );

  Future<Product> patchProduct(int id, Map<String, dynamic> fields) async =>
      Product.fromJson(await _client.patch(ApiConstants.product(id), fields));

  Future<Product> deleteProduct(int id) async =>
      Product.fromJson(await _client.delete(ApiConstants.product(id)));
}
