import 'dart:convert';

Map<String, dynamic>? decodeJwtPayload(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    final data = jsonDecode(payload);
    return data is Map<String, dynamic> ? data : null;
  } catch (_) {
    return null;
  }
}

int? userIdFromToken(String token) {
  final sub = decodeJwtPayload(token)?['sub'];
  if (sub is int) return sub;
  if (sub is String) return int.tryParse(sub);
  return null;
}
