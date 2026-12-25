import 'package:dio/dio.dart';
import 'package:e_commerce/core/network/dio_client.dart';
import 'package:e_commerce/core/utils/jwt.dart';
import 'package:e_commerce/data/models/product.dart';
import 'package:e_commerce/data/services/cart_service.dart';
import 'package:e_commerce/providers/cart_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_adapter.dart';

Product product(int id) => Product(id: id, title: 'P$id', price: 10.0 * id);

void main() {
  test('JWT payload gives the user id', () {
    const token =
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.'
        'eyJzdWIiOjIsInVzZXIiOiJtb3JfMjMxNCIsImlhdCI6MTcwMDAwMDAwMH0.'
        'signature';
    expect(userIdFromToken(token), 2);
    expect(userIdFromToken('not-a-token'), isNull);
  });

  group('CartProvider server sync', () {
    late FakeAdapter adapter;
    late CartProvider cart;

    setUp(() {
      adapter = FakeAdapter(
        (o) => switch ((o.method, o.path)) {
          ('GET', '/carts/user/1') => (
            200,
            [
              {
                'id': 1,
                'userId': 1,
                'date': '2020-03-02T00:00:00.000Z',
                'products': [
                  {'productId': 1, 'quantity': 4},
                ],
              },
              {
                'id': 5,
                'userId': 1,
                'date': '2020-03-04T00:00:00.000Z',
                'products': [
                  {'productId': 2, 'quantity': 1},
                  {'productId': 3, 'quantity': 2},
                ],
              },
            ],
          ),
          ('PUT', '/carts/5') => (200, {'id': 5, ...o.data as Map}),
          ('DELETE', '/carts/5') => (200, {'id': 5, 'userId': 1}),
          ('POST', '/carts') => (200, {'id': 11, ...o.data as Map}),
          _ => (404, 'Not found'),
        },
      );
      final client = DioClient(
        dio: Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com'))
          ..httpClientAdapter = adapter,
      );
      cart = CartProvider(
        CartService(client),
        lookup: (id) async => product(id),
        syncDelay: const Duration(hours: 1),
      );
    });

    tearDown(() => cart.dispose());

    test('attach restores the latest server cart', () async {
      await cart.attach(1);
      expect(cart.serverCartId, 5);
      expect(cart.count, 3);
      expect(cart.total, 20 + 60);
    });

    test('changes are sent with PUT, empty cart with DELETE', () async {
      await cart.attach(1);
      cart.add(product(4));
      await cart.push();
      final put = adapter.requests.last;
      expect(put.method, 'PUT');
      expect((put.data as Map)['products'], hasLength(3));

      cart.clear();
      await cart.push();
      expect(adapter.requests.last.method, 'DELETE');
      expect(cart.serverCartId, isNull);
    });

    test('checkout posts an order and clears the cart', () async {
      await cart.attach(1);
      final order = await cart.checkout(1);
      expect(order.id, 11);
      expect(cart.count, 0);
      expect(cart.orders.first.id, 11);
      expect(adapter.requests.last.method, 'DELETE');
    });
  });
}
