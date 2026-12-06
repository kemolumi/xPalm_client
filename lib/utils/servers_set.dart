import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:qsu/qsu.dart';

class ServerInfo {
  final String name;
  final InternetAddress ip;
  final int port;

  ServerInfo({required this.name, required this.ip, required this.port});

  static ServerInfo? fromConnectionString(String connectionString) {
    final pieces = connectionString.split("|");
    if (pieces.length != 2) return null;

    try {
      final name = utf8.decode(base64Decode(pieces[0]));
      final parsed = parseAddress(utf8.decode(base64Decode(pieces[1])));

      return ServerInfo(
        name: name,
        ip: InternetAddress(parsed.hostname!),
        port: parsed.port!,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ServerInfo &&
      ip.address == other.ip.address &&
      port == other.port;

  @override
  int get hashCode => Object.hash(ip.address, port);
}

class ServersSetNotifier extends ValueNotifier<Set<ServerInfo>> {
  ServersSetNotifier() : super({});

  void add(ServerInfo listItem) {
    value.add(listItem);
    notifyListeners();
  }

  void clear() {
    value.clear();
    notifyListeners();
  }
}
