import 'dart:convert';
import 'package:web_socket_channel/io.dart';

import '../constants/api.dart';

class WebSocketService {
  IOWebSocketChannel? _channel;

  void connect(int groupId, Function(Map<String, dynamic>) onMessage) {
    final url = ApiConstants.wsGroup(groupId);

    print('WS CONNECTING TO: $url');

    _channel = IOWebSocketChannel.connect(Uri.parse(url));

    _channel!.stream.listen(
      (message) {
        print('WS RAW MESSAGE: $message');

        final data = jsonDecode(message);
        onMessage(data);
      },
      onError: (error) {
        print('WebSocket error: $error');
      },
      onDone: () {
        print('WebSocket disconnected');
      },
    );
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
}
