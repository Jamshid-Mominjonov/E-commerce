import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    final serverMessage = data is String && data.isNotEmpty ? data : null;
    final message = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 'Server javob bermadi (timeout)',
      DioExceptionType.connectionError => "Internetga ulanib bo'lmadi",
      DioExceptionType.badResponse =>
        serverMessage ?? 'Server xatosi: $status',
      DioExceptionType.cancel => "So'rov bekor qilindi",
      _ => "Noma'lum xatolik",
    };
    return ApiException(message, statusCode: status);
  }

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
