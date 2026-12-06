// ignore_for_file: constant_identifier_names

import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:synchronized/synchronized.dart';
import 'package:vibration/vibration.dart';

enum KeyAction {
  press(1),
  release(0);

  const KeyAction(this.value);
  final int value;
}

enum ControllerButton {
  Up(0),
  Down(1),
  Left(2),
  Right(3),
  Start(4),
  Back(5),
  LeftThumb(6),
  RightThumb(7),
  LeftShoulder(8),
  RightShoulder(9),
  Guide(10),
  A(11),
  B(12),
  X(13),
  Y(14);

  const ControllerButton(this.value);
  final int value;
}

enum ControllerTrigger {
  Left(0),
  Right(1);

  const ControllerTrigger(this.value);
  final int value;
}

enum ControllerJoystick {
  Left(0),
  Right(1);

  const ControllerJoystick(this.value);
  final int value;
}

class ClientProvider extends ChangeNotifier {
  bool authorized = false;
  bool connected = false;
  bool connecting = false;

  RawSocket? tcpClient;
  RawDatagramSocket? udpClient;

  late InternetAddress destinationIp;
  late int destinationPort;

  int ping = 0;
  int _pingStamp = DateTime.now().millisecondsSinceEpoch;
  Timer? _pingTimer;

  /// Serializes connect / disconnect.
  final Lock _lifecycleLock = Lock();

  final Uint8List _joystickPacket = Uint8List(6)..[0] = 4;
  late final ByteData _joystickView = ByteData.sublistView(_joystickPacket);

  Future<void> connect(String ip, int port) {
    return _lifecycleLock.synchronized(() async {
      // Tear down any previous connection first (lock already held).
      _disconnectInternal();

      connecting = true;
      Timer.run(() => notifyListeners());

      final address = InternetAddress(ip);
      RawSocket? tcp;
      RawDatagramSocket? udp;

      try {
        tcp = await RawSocket.connect(address, port);
        tcp.setOption(SocketOption.tcpNoDelay, true);
        udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, tcp.port);
      } catch (_) {
        tcp?.close();
        udp?.close();

        connecting = false;
        Timer.run(() => notifyListeners());
        rethrow;
      }

      destinationIp = address;
      destinationPort = port;
      tcpClient = tcp;
      udpClient = udp;
      connected = true;
      authorized = false;
      connecting = false;

      Timer.run(() => notifyListeners());

      final socket = tcp;
      socket.listen(
        (event) {
          // Ignore events from a socket that is no longer the active one.
          if (event != RawSocketEvent.read || !identical(socket, tcpClient)) {
            return;
          }

          final flag = socket.read(1);
          if (flag == null) return;

          switch (flag[0]) {
            case 0:
              disconnect();
            case 1:
              _authorizedEvent();
            case 2:
              _vibrationEvent(socket);
            case 5:
              _pingPongEvent();
          }
        },
        onError: (error) => _onSocketClosed(socket),
        onDone: () => _onSocketClosed(socket),
        cancelOnError: true,
      );
    });
  }

  void _onSocketClosed(RawSocket socket) {
    // A stale socket closing must not tear down a newer connection.
    if (identical(socket, tcpClient)) disconnect();
  }

  void _authorizedEvent() {
    if (!connected) return;
    authorized = true;
    Timer.run(() => notifyListeners());

    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!connected || !authorized) {
        timer.cancel();
        return;
      }
      _pingStamp = DateTime.now().millisecondsSinceEpoch;
      tcpClient?.write([5]);
    });
  }

  void _pingPongEvent() {
    ping = DateTime.now().millisecondsSinceEpoch - _pingStamp;
    Timer.run(() => notifyListeners());
  }

  void _vibrationEvent(RawSocket socket) {
    final data = socket.read(3);
    if (data == null || data[0] == 0) {
      Vibration.cancel();
      return;
    }

    final duration = ByteData.sublistView(data, 1, 3).getUint16(0, Endian.big);

    Vibration.vibrate(duration: duration, amplitude: data[0]);
  }

  void authorize(String code) {
    if (!connected) return;

    tcpClient?.write(
      [1] + code.split("").map((token) => int.parse(token)).toList(),
    );
  }

  void sendKey(ControllerButton key, KeyAction action) {
    if (!connected) return;
    tcpClient?.write([2, key.value, action.value]);
  }

  void sendTrigger(ControllerTrigger trigger, int power) {
    if (!connected) return;
    tcpClient?.write([3, trigger.value, power]);
  }

  void sendJoystick(ControllerJoystick joystick, int x, int y) {
    if (!connected) return;
    _joystickPacket[1] = joystick.value;
    _joystickView.setInt16(2, x, Endian.big);
    _joystickView.setInt16(4, y, Endian.big);
    udpClient?.send(_joystickPacket, destinationIp, destinationPort);
  }

  Future<void> disconnect() {
    return _lifecycleLock.synchronized(_disconnectInternal);
  }

  void _disconnectInternal() {
    final wasConnected = connected || tcpClient != null || udpClient != null;

    _pingTimer?.cancel();
    _pingTimer = null;

    tcpClient?.close();
    udpClient?.close();
    tcpClient = null;
    udpClient = null;

    connected = false;
    authorized = false;

    if (wasConnected) Timer.run(() => notifyListeners());
  }
}
