import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../constants/api_constants.dart';
import '../model/message_model.dart';
import '../utils/json_parser.dart';
import 'storage_service.dart';

typedef MessageCallback = void Function(MessageModel message);
typedef ConnectionCallback = void Function(bool connected);

class WebSocketService {
  WebSocketService(this._storage);

  final StorageService _storage;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  int? _conversationId;
  bool _disposed = false;
  bool _isConnecting = false;
  bool _isConnected = false;
  int _reconnectAttempts = 0;
  static const _maxReconnectAttempts = 8;
  static const _connectTimeout = Duration(seconds: 15);

  MessageCallback? onMessage;
  ConnectionCallback? onConnectionChanged;

  bool get isConnected => _isConnected;

  Future<void> connect(int conversationId) async {
    _conversationId = conversationId;
    _disposed = false;
    _reconnectAttempts = 0;
    _reconnectTimer?.cancel();
    await _tearDown(notify: false);
    await _establishConnection();
  }

  Future<void> _establishConnection() async {
    if (_disposed || _conversationId == null || _isConnecting) return;

    final token = await _storage.getToken();
    if (token == null || token.isEmpty || _disposed) {
      _setConnected(false);
      return;
    }

    _isConnecting = true;
    await _tearDown(notify: false);

    try {
      final uri = Uri.parse(
        ApiConstants.wsChatUrl(_conversationId!, token),
      );
      final channel = WebSocketChannel.connect(uri);
      _channel = channel;

      await channel.ready.timeout(_connectTimeout);

      if (_disposed || _conversationId == null) {
        await channel.sink.close();
        _channel = null;
        return;
      }

      _reconnectAttempts = 0;
      _setConnected(true);

      _subscription = channel.stream.listen(
        _onData,
        onError: (_) => _handleDisconnect(),
        onDone: _handleDisconnect,
        cancelOnError: false,
      );
    } catch (_) {
      _channel = null;
      _handleDisconnect();
    } finally {
      _isConnecting = false;
    }
  }

  void _onData(dynamic data) {
    try {
      final decoded = data is String ? jsonDecode(data) : data;
      final map = JsonParser.asMap(decoded);
      if (map == null) return;

      final type = JsonParser.parseString(map['type'])?.toLowerCase();
      if (type == 'ping') {
        _sendJson({'type': 'pong'});
        return;
      }
      if (type == 'pong' || type == 'connection_established') {
        return;
      }

      final messageMap = JsonParser.asMap(map['message']) ??
          JsonParser.asMap(map['data']) ??
          map;

      _storage.getUserId().then((userId) {
        final model = MessageModel.fromJson(
          messageMap,
          currentUserId: userId,
        );
        if (!model.hasDisplayableContent) return;
        onMessage?.call(model);
      });
    } catch (_) {
      // Ignore malformed websocket payloads (heartbeats, etc.)
    }
  }

  void _sendJson(Map<String, dynamic> payload) {
    try {
      _channel?.sink.add(jsonEncode(payload));
    } catch (_) {}
  }

  void _handleDisconnect() {
    if (_isConnecting) return;

    final wasConnected = _isConnected;
    _tearDownSync();

    if (wasConnected) {
      _setConnected(false);
    }

    if (_disposed || _conversationId == null) return;
    if (_reconnectAttempts >= _maxReconnectAttempts) return;
    if (_reconnectTimer?.isActive ?? false) return;

    _reconnectAttempts++;
    final delay = Duration(
      seconds: (_reconnectAttempts * 2).clamp(2, 30),
    );
    _reconnectTimer = Timer(delay, () {
      if (!_disposed && _conversationId != null) {
        _establishConnection();
      }
    });
  }

  void _setConnected(bool value) {
    if (_isConnected == value) return;
    _isConnected = value;
    onConnectionChanged?.call(value);
  }

  Future<void> _tearDown({bool notify = false}) async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _subscription?.cancel();
    _subscription = null;
    try {
      await _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    if (notify) _setConnected(false);
  }

  void _tearDownSync() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _subscription?.cancel();
    _subscription = null;
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    _isConnected = false;
  }

  Future<void> disconnect() async {
    _disposed = true;
    _conversationId = null;
    _reconnectAttempts = 0;
    _isConnecting = false;
    final wasConnected = _isConnected;
    await _tearDown(notify: false);
    if (wasConnected) {
      _isConnected = false;
      onConnectionChanged?.call(false);
    }
  }

  /// Call when user returns to chat after max reconnect attempts.
  Future<void> retryConnection() async {
    if (_conversationId == null || _disposed) return;
    _reconnectAttempts = 0;
    _reconnectTimer?.cancel();
    await _establishConnection();
  }
}
