import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const User._();

  const factory User({
    required int id,
    required String email,
    required String username,
    @Default('') String password,
    required Name name,
    Address? address,
    @Default('') String phone,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  String get fullName => '${_cap(name.firstname)} ${_cap(name.lastname)}';

  static String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

@freezed
abstract class Name with _$Name {
  const factory Name({required String firstname, required String lastname}) =
      _Name;

  factory Name.fromJson(Map<String, dynamic> json) => _$NameFromJson(json);
}

@freezed
abstract class Address with _$Address {
  const factory Address({
    @Default('') String city,
    @Default('') String street,
    @Default(0) int number,
    @Default('') String zipcode,
    Geolocation? geolocation,
  }) = _Address;

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);
}

@freezed
abstract class Geolocation with _$Geolocation {
  const factory Geolocation({
    @Default('') String lat,
    @Default('') String long,
  }) = _Geolocation;

  factory Geolocation.fromJson(Map<String, dynamic> json) =>
      _$GeolocationFromJson(json);
}
