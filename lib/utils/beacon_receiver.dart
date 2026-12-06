import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_multicast_lock/flutter_multicast_lock.dart';

import 'servers_set.dart';

class BeaconReceiver {
  late RawDatagramSocket socket;
  InternetAddress multicastGroup = InternetAddress("224.3.29.115");
  int port = 45783;

  ServersSetNotifier serversSet = ServersSetNotifier();

  final flutterMulticastLock = FlutterMulticastLock();

  bind() async {
    await flutterMulticastLock.acquireMulticastLock();

    socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port);
    socket.joinMulticast(multicastGroup);
    socket.readEventsEnabled = true;

    socket.listen(
      (RawSocketEvent event) {
        if (event != RawSocketEvent.read) return;

        final datagram = socket.receive();
        if (datagram == null || socket.address == datagram.address) return;

        final message = datagram.data;
        if (message.first != 1) return;

        _receiveHandler();

        final serverName = String.fromCharCodes(message.sublist(3));
        serversSet.add(
          ServerInfo(
            name: serverName,
            ip: datagram.address,
            port: ByteData.sublistView(message.sublist(1, 3)).getUint16(0),
          ),
        );
      },
    );
  }

  _receiveHandler() {}

  dispose() async {
    serversSet.clear();
    await flutterMulticastLock.releaseMulticastLock();
    socket.close();
  }
}
