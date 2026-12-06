import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:xpalm_client/client_provider.dart';

class PingDisplay extends StatelessWidget {
  const PingDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ClientProvider>(
      builder: (context, clientProvider, _) => Text("${clientProvider.ping}ms"),
    );
  }
}
