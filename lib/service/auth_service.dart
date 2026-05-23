import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../model/login_response.dart';
import '../utils/api_exception.dart';
import '../utils/json_parser.dart';
import 'api_client.dart';
import 'storage_service.dart';

class AuthService {
  AuthService(this._apiClient, this._storage);

  final ApiClient _apiClient;
  final StorageService _storage;

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );

      final data = JsonParser.asMap(response.data) ?? {};
      final loginResponse = LoginResponse.fromJson(
        data,
        accessToken: _tokenFromHeaders(response.headers),
        refreshToken: _refreshFromHeaders(response.headers),
      );

      await _storage.saveToken(loginResponse.accessToken);
      if (loginResponse.userId != null) {
        await _storage.saveUserId(loginResponse.userId!);
      }

      return loginResponse;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<void> logout() => _storage.clearAll();

  Future<bool> isLoggedIn() => _storage.hasToken();

  ApiException _mapDioError(DioException e) {
    final status = e.response?.statusCode;
    final data = JsonParser.asMap(e.response?.data);

    String message = 'Something went wrong';
    if (data != null) {
      message = JsonParser.parseString(
            data['message'] ??
                data['detail'] ??
                data['error'] ??
                (data['non_field_errors'] is List &&
                        (data['non_field_errors'] as List).isNotEmpty
                    ? (data['non_field_errors'] as List).first.toString()
                    : null),
          ) ??
          message;
    }

    if (status == 401 || status == 400) {
      message = 'Invalid email or password';
    }

    return ApiException(message, statusCode: status);
  }

  /// API returns JWT in response headers, not in the JSON body.
  String? _tokenFromHeaders(Headers headers) {
    final auth = _headerValue(headers, 'authorization');
    if (auth == null) return null;
    if (auth.toLowerCase().startsWith('bearer ')) {
      return auth.substring(7).trim();
    }
    return auth.trim();
  }

  String? _refreshFromHeaders(Headers headers) =>
      _headerValue(headers, 'refresh-token');

  String? _headerValue(Headers headers, String name) {
    final values = headers.value(name) ?? headers[name];
    if (values == null) return null;
    if (values is List && values.isNotEmpty) return values.first.toString();
    return values.toString();
  }
}
