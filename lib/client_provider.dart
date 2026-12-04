// ignore_for_file: constant_identifier_names

import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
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
  bool connection = false;
  late RawSocket tcpClient;
  late RawDatagramSocket udpClient;
  int ping = 0;
  int start = DateTime.now().millisecondsSinceEpoch;
  late InternetAddress destinationIp;
  late int destinationPort;

  connect(String ip, int port) async {
    destinationIp = InternetAddress(ip);
    destinationPort = port;

    tcpClient = await RawSocket.connect(destinationIp, port);
    tcpClient.setOption(SocketOption.tcpNoDelay, true);

    udpClient =
        await RawDatagramSocket.bind(InternetAddress.anyIPv4, tcpClient.port);

    connection = true;
    authorized = false;
    Timer.run(() => notifyListeners());

    authorizedEvent() {
      authorized = true;
      Timer.run(() => notifyListeners());

      Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!connection || !authorized) {
          timer.cancel();
          return;
        }
        start = DateTime.now().millisecondsSinceEpoch;
        tcpClient.write([5]);
      });
    }

    pingPongEvent() {
      ping = DateTime.now().millisecondsSinceEpoch - start;
      Timer.run(() => notifyListeners());
    }

    vibrationEvent() {
      final data = tcpClient.read(3);
      if (data == null || data[0] == 0) {
        Vibration.cancel();
        return;
      }

      final duration =
          ByteData.sublistView(data, 1, 3).getUint16(0, Endian.big);

      Vibration.vibrate(duration: duration, amplitude: data[0]);
    }

    tcpClient.listen(
      (event) {
        if (!(event == RawSocketEvent.read)) return;

        final flag = tcpClient.read(1);
        if (flag == null) return;

        switch (flag[0]) {
          case 0:
            disconnect();
          case 1:
            authorizedEvent();
          case 2:
            vibrationEvent();
          case 5:
            pingPongEvent();
        }
      },
      onError: (error) {
        disconnect();
      },
      onDone: () {
        disconnect();
      },
      cancelOnError: true,
    );
  }

  authorize(String code) {
    if (!connection) return;

    tcpClient
        .write([1] + code.split("").map((token) => int.parse(token)).toList());
  }

  sendKey(ControllerButton key, KeyAction action) {
    tcpClient.write([2, key.value, action.value]);
  }

  sendTrigger(ControllerTrigger trigger, int power) {
    if (!connection) return;
    tcpClient.write([3, trigger.value, power]);
  }

  sendJoystick(ControllerJoystick joystick, int x, int y) {
    if (!connection) return;
    udpClient.send(
      [4, joystick.value] + _int16ToUint8List(x) + _int16ToUint8List(y),
      destinationIp,
      destinationPort,
    );
  }

  disconnect() {
    if (connection) {
      tcpClient.close();
      udpClient.close();
    }

    connection = false;
    authorized = false;

    Timer.run(() => notifyListeners());
  }

  Uint8List _int16ToUint8List(int value) {
    ByteData byteData = ByteData(2);
    byteData.setInt16(0, value, Endian.big);

    return byteData.buffer.asUint8List();
  }
}
