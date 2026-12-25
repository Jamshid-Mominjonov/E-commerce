import 'package:dio/dio.dart';
import 'package:e_commerce/core/network/api_exception.dart';
import 'package:e_commerce/core/network/dio_client.dart';
import 'package:e_commerce/data/models/models.dart';
import 'package:e_commerce/data/services/auth_service.dart';
import 'package:e_commerce/data/services/cart_service.dart';
import 'package:e_commerce/data/services/product_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_adapter.dart';

const productJson = {
  'id': 1,
  'title': 'Fjallraven - Foldsack No. 1 Backpack',
  'price': 109.95,
  'description': 'Your perfect pack for everyday use',
  'category': "men's clothing",
  'image': 'https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg',
  'rating': {'rate': 3.9, 'count': 120},
};

const userJson = {
  'address': {
    'geolocation': {'lat': '-37.3159', 'long': '81.1496'},
    'city': 'kilcoole',
    'street': 'new road',
    'number': 7682,
    'zipcode': '12926-3874',
  },
  'id': 1,
  'email': 'john@gmail.com',
  'username': 'johnd',
  'password': 'm38rmF\$',
  'name': {'firstname': 'john', 'lastname': 'doe'},
  'phone': '1-570-236-7033',
  '__v': 0,
};

void main() {
  group('Freezed models', () {
    test('Product: int price, nested rating, equality, copyWith', () {
      final product = Product.fromJson(productJson);
      expect(product.rating.count, 120);
      expect(product.toJson(), productJson);
      expect(Product.fromJson(productJson), product);
      expect(product.copyWith(price: 10).price, 10);
      final cheap = Product.fromJson({'id': 2, 'title': 'x', 'price': 695});
      expect(cheap.price, 695.0);
      expect(cheap.rating.rate, 0);
    });

    test('User: nested name/address, extra fields ignored', () {
      final user = User.fromJson(userJson);
      expect(user.fullName, 'John Doe');
      expect(user.address?.geolocation?.long, '81.1496');
      expect(user.toJson().containsKey('__v'), isFalse);
    });

    test('Cart: date and products', () {
      final cart = Cart.fromJson({
        'id': 1,
        'userId': 1,
        'date': '2020-03-02T00:00:00.000Z',
        'products': [
          {'productId': 1, 'quantity': 4},
        ],
      });
      expect(cart.date?.year, 2020);
      expect(cart.products.single.quantity, 4);
    });
  });

  group('Dio services', () {
    late FakeAdapter adapter;
    late DioClient client;

    setUp(() {
      adapter = FakeAdapter(
        (options) => switch ((options.method, options.path)) {
          ('GET', '/products') => (200, [productJson]),
          ('GET', '/products/categories') => (200, ['electronics']),
          ('POST', '/carts') => (200, {'id': 11, ...options.data as Map}),
          ('POST', '/auth/login') => (200, {'token': 'jwt-token'}),
          _ => (404, 'Not found'),
        },
      );
      client = DioClient(
        dio: Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com'))
          ..httpClientAdapter = adapter,
        tokenProvider: () => 'jwt-token',
      );
    });

    test('Products with limit and sort', () async {
      final service = ProductService(client);
      final products = await service.getProducts(limit: 5, sort: SortOrder.desc);
      expect(products.single.id, 1);
      expect(adapter.requests.last.queryParameters, {
        'limit': 5,
        'sort': 'desc',
      });
      expect(await service.getCategories(), ['electronics']);
      expect(
        adapter.requests.last.headers['Authorization'],
        'Bearer jwt-token',
      );
    });

    test('POST cart sends freezed JSON', () async {
      final cart = await CartService(client).addCart(
        CartRequest(
          userId: 1,
          date: DateTime(2026, 12, 25),
          products: const [CartProduct(productId: 1, quantity: 2)],
        ),
      );
      expect(cart.id, 11);
      expect(cart.products.single.quantity, 2);
      final body = adapter.requests.last.data as Map<String, dynamic>;
      expect(body['products'], [
        {'productId': 1, 'quantity': 2},
      ]);
    });

    test('Login and errors', () async {
      final token = await AuthService(
        client,
      ).login(const LoginRequest(username: 'mor_2314', password: '83r5^_'));
      expect(token.token, 'jwt-token');
      await expectLater(
        ProductService(client).getProduct(999),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 404)),
      );
    });
  });
}
