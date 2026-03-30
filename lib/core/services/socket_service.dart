import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter/foundation.dart';

class SocketService extends ChangeNotifier {
  late io.Socket socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  void init(String userId) {
    socket = io.io('http://localhost:5000', io.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .build());

    socket.connect();

    socket.onConnect((_) {
      _isConnected = true;
      print('Connected to socket server');
      socket.emit('join', userId);
      notifyListeners();
    });

    socket.onDisconnect((_) {
      _isConnected = false;
      print('Disconnected from socket server');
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
