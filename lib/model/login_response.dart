import '../utils/json_parser.dart';

class LoginResponse {
  LoginResponse({required this.accessToken, this.refreshToken, this.userId});

  final String accessToken;
  final String? refreshToken;
  final int? userId;

  factory LoginResponse.fromJson(
    Map<String, dynamic> json, {
    String? accessToken,
    String? refreshToken,
  }) {
    final data = JsonParser.asMap(json['data']) ?? json;
    final user = JsonParser.asMap(data['user']);

    String? token = accessToken ??
        JsonParser.parseString(
          data['access'] ??
              data['access_token'] ??
              data['token'] ??
              data['jwt'] ??
              json['access'] ??
              json['access_token'] ??
              json['token'],
        );

    token ??= _extractFromNested(data);

    if (token == null || token.isEmpty) {
      throw Exception('Access token not found in login response');
    }

    return LoginResponse(
      accessToken: token,
      refreshToken: refreshToken ??
          JsonParser.parseString(
            data['refresh'] ?? data['refresh_token'] ?? json['refresh'],
          ),
      userId: JsonParser.parseInt(
        user?['id'] ??
            data['user_id'] ??
            data['id'] ??
            data['candidate_id'],
      ),
    );
  }

  static String? _extractFromNested(Map<String, dynamic> data) {
    for (final key in ['user', 'candidate', 'profile']) {
      final nested = JsonParser.asMap(data[key]);
      if (nested != null) {
        final t = JsonParser.parseString(
          nested['access'] ?? nested['access_token'] ?? nested['token'],
        );
        if (t != null && t.isNotEmpty) return t;
      }
    }
    return null;
  }
}
