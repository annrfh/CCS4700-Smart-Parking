import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_browser_client.dart';

import 'app_config.dart';

/// Connects to EMQX over secure WebSocket and keeps the latest ESP32 values.
class MqttService extends ChangeNotifier {
  static const String topicFilter = 'smartparking/#';
  static const String topicSlot1 = 'smartparking/slot1';
  static const String topicSlot2 = 'smartparking/slot2';
  static const String topicAvailable = 'smartparking/available';
  static const String topicGate = 'smartparking/gate';

  MqttBrowserClient? _client;

  bool connected = false;
  String statusMessage = 'Not connected';

  // Latest values from the ESP32. UNKNOWN means nothing received yet.
  String slot1 = 'UNKNOWN'; // AVAILABLE / OCCUPIED / ERROR
  String slot2 = 'UNKNOWN';
  int? available; // null until received
  String gate = 'UNKNOWN'; // OPEN / CLOSED

  Future<void> connect() async {
    final clientId = 'dashboard-${DateTime.now().millisecondsSinceEpoch}';

    final client = MqttBrowserClient.withPort(
      'wss://${AppConfig.mqttHost}/mqtt',
      clientId,
      AppConfig.mqttPort,
    );

    client.keepAlivePeriod = 30;
    client.autoReconnect = true;
    client.resubscribeOnAutoReconnect = true;
    client.logging(on: false);

    client.onConnected = () => _setStatus(true, 'Connected to EMQX');
    client.onDisconnected = () => _setStatus(false, 'Disconnected');
    client.onAutoReconnect = () => _setStatus(false, 'Reconnecting...');
    client.onAutoReconnected = () => _setStatus(true, 'Reconnected');

    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(AppConfig.mqttUsername, AppConfig.mqttPassword)
        .startClean();

    _client = client;
    _setStatus(false, 'Connecting...');

    try {
      await client.connect();
    } catch (e) {
      _setStatus(false, 'Connection failed: $e');
      client.disconnect();
      return;
    }

    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      _setStatus(false, 'Connection failed: ${client.connectionStatus}');
      client.disconnect();
      return;
    }

    client.subscribe(topicFilter, MqttQos.atLeastOnce);

    client.updates!.listen((events) {
      for (final event in events) {
        final message = event.payload as MqttPublishMessage;
        final payload = MqttPublishPayload.bytesToStringAsString(
          message.payload.message,
        );
        _handleMessage(event.topic, payload.trim());
      }
    });
  }

  void _handleMessage(String topic, String payload) {
    switch (topic) {
      case topicSlot1:
        slot1 = payload;
        break;
      case topicSlot2:
        slot2 = payload;
        break;
      case topicAvailable:
        available = int.tryParse(payload);
        break;
      case topicGate:
        gate = payload;
        break;
      default:
        return; // ignore any other topic
    }
    notifyListeners();
  }

  void _setStatus(bool isConnected, String message) {
    connected = isConnected;
    statusMessage = message;
    notifyListeners();
  }

  void disconnect() {
    _client?.disconnect();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}