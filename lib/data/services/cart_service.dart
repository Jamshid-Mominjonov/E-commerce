import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/cart.dart';

class CartService {
  const CartService(this._client);

  final DioClient _client;

  List<Cart> _list(List<dynamic> data) =>
      data.map((e) => Cart.fromJson(e as Map<String, dynamic>)).toList();

  String _day(DateTime date) => date.toIso8601String().substring(0, 10);

  Future<List<Cart>> getCarts({
    int? limit,
    String? sort,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final data = await _client.get<List<dynamic>>(
      ApiConstants.carts,
      query: {
        'limit': ?limit,
        'sort': ?sort,
        if (startDate != null) 'startdate': _day(startDate),
        if (endDate != null) 'enddate': _day(endDate),
      },
    );
    return _list(data);
  }

  Future<Cart> getCart(int id) async =>
      Cart.fromJson(await _client.get(ApiConstants.cart(id)));

  Future<List<Cart>> getUserCarts(int userId) async =>
      _list(await _client.get<List<dynamic>>(ApiConstants.userCarts(userId)));

  Future<Cart> addCart(CartRequest request) async =>
      Cart.fromJson(await _client.post(ApiConstants.carts, request.toJson()));

  Future<Cart> updateCart(int id, CartRequest request) async =>
      Cart.fromJson(await _client.put(ApiConstants.cart(id), request.toJson()));

  Future<Cart> deleteCart(int id) async =>
      Cart.fromJson(await _client.delete(ApiConstants.cart(id)));
}
