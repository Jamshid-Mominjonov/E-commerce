import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/auth.dart';

class AuthService {
  const AuthService(this._client);

  final DioClient _client;

  Future<AuthToken> login(LoginRequest request) async => AuthToken.fromJson(
    await _client.post(ApiConstants.login, request.toJson()),
  );
}
