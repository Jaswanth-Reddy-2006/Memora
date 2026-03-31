import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class SocketService extends ChangeNotifier {
  late io.Socket socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  void init(String userId) {
    // Socket.IO usually connects to the root, not /api
    final String serverUrl = ApiClient.baseUrl.replaceAll('/api', '');
    debugPrint('🔌 [SocketService] Connecting to: $serverUrl');

    socket = io.io(serverUrl, io.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .build());

    socket.connect();

    socket.onConnect((_) {
      _isConnected = true;
      debugPrint('Connected to socket server');
      socket.emit('join', userId);
      notifyListeners();
    });

    socket.onDisconnect((_) {
      _isConnected = false;
      debugPrint('Disconnected from socket server');
      notifyListeners();
    });
  }

  void on(String event, Function(dynamic) handler) {
    socket.on(event, handler);
  }

  void disconnect() {
    socket.disconnect();
  }
}
