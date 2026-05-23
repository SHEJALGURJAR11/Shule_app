import '../model/login_response.dart';
import '../service/auth_service.dart';
import '../service/websocket_service.dart';

class AuthRepo {
  AuthRepo(this._authService, this._webSocketService);

  final AuthService _authService;
  final WebSocketService _webSocketService;

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) =>
      _authService.login(email: email, password: password);

  Future<void> logout() async {
    await _webSocketService.disconnect();
    await _authService.logout();
  }

  Future<bool> isLoggedIn() => _authService.isLoggedIn();
}
