import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:xpalm_client/screens/scan_qr.dart';
import 'package:xpalm_client/utils/beacon_receiver.dart';
import '../client_provider.dart';
import 'enter_pin.dart';

class Connect extends StatefulWidget {
  const Connect({super.key});

  @override
  State<StatefulWidget> createState() => _ConnectState();
}

class _ConnectState extends State<Connect> {
  late ClientProvider clientProvider;
  BeaconReceiver serverSearch = BeaconReceiver();

  @override
  void initState() {
    try {
      clientProvider.disconnect();
    } catch (_) {}
    serverSearch.bind();
    super.initState();
  }

  @override
  void didChangeDependencies() {
    clientProvider = Provider.of<ClientProvider>(context, listen: false);
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    serverSearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          serverSearch.dispose();
          serverSearch.bind();
          await Future.delayed(const Duration(seconds: 1));
        },
        child: CustomScrollView(
          slivers: [
            const SliverAppBar.large(
              leading: Icon(Icons.dangerous),
              title: Text("Ctrlctrl client"),
            ),
            ValueListenableBuilder(
              valueListenable: serverSearch.serversSet,
              builder: (context, sv, _) => SliverList.builder(
                itemCount: sv.length,
                itemBuilder: (context, index) {
                  final info = sv.elementAt(index);
                  return InkWell(
                    onTap: () => showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (context) => PopScope(
                        canPop: false,
                        child: EnterPin(info: info),
                      ),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.laptop_windows),
                      title: Text(info.name),
                      subtitle: Text("${info.ip.address}:${info.port}"),
                      trailing: const Icon(Icons.link),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [
          FloatingActionButton.extended(
            heroTag: "qrFloat",
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ScanQr()),
              );
            },
            icon: const Icon(Icons.qr_code),
            label: const Text("Scan QR code"),
          ),
          FloatingActionButton.extended(
            heroTag: "manualFloat",
            onPressed: () {},
            icon: const Icon(Icons.edit),
            label: const Text("Connect manually"),
          ),
        ],
      ),
    );
  }
}
