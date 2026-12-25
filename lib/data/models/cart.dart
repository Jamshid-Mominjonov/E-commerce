import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart.freezed.dart';
part 'cart.g.dart';

@freezed
abstract class Cart with _$Cart {
  const factory Cart({
    required int id,
    required int userId,
    DateTime? date,
    @Default([]) List<CartProduct> products,
  }) = _Cart;

  factory Cart.fromJson(Map<String, dynamic> json) => _$CartFromJson(json);
}

@freezed
abstract class CartProduct with _$CartProduct {
  const factory CartProduct({required int productId, required int quantity}) =
      _CartProduct;

  factory CartProduct.fromJson(Map<String, dynamic> json) =>
      _$CartProductFromJson(json);
}

@freezed
abstract class CartRequest with _$CartRequest {
  const factory CartRequest({
    required int userId,
    required DateTime date,
    required List<CartProduct> products,
  }) = _CartRequest;

  factory CartRequest.fromJson(Map<String, dynamic> json) =>
      _$CartRequestFromJson(json);
}
