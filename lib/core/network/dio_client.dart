import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import 'api_exception.dart';

class DioClient {
  DioClient({Dio? dio, String? Function()? tokenProvider})
    : dio = dio ?? Dio(_options) {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = tokenProvider?.call();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
    if (kDebugMode) {
      this.dio.interceptors.add(
        LogInterceptor(requestHeader: false, responseHeader: false),
      );
    }
  }

  static final _options = BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
  );

  final Dio dio;

  Future<T> _run<T>(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data as T;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _run(() => dio.get<dynamic>(path, queryParameters: query));

  Future<T> post<T>(String path, Object? body) =>
      _run(() => dio.post<dynamic>(path, data: body));

  Future<T> put<T>(String path, Object? body) =>
      _run(() => dio.put<dynamic>(path, data: body));

  Future<T> patch<T>(String path, Object? body) =>
      _run(() => dio.patch<dynamic>(path, data: body));

  Future<T> delete<T>(String path) => _run(() => dio.delete<dynamic>(path));
}
