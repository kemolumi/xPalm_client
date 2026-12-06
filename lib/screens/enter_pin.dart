import 'package:fluttertoast/fluttertoast.dart';
import 'package:material3_expressive_loading_indicator/material3_expressive_loading_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:xpalm_client/utils/servers_set.dart';
import '../client_provider.dart';
import '../screens/interact.dart';
import 'package:provider/provider.dart';

class EnterPin extends StatefulWidget {
  final ServerInfo info;
  const EnterPin({super.key, required this.info});

  @override
  State<StatefulWidget> createState() => _EnterPinState();
}

class _EnterPinState extends State<EnterPin> {
  TextEditingController code = TextEditingController();
  ClientProvider? _clientProvider;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    Provider.of<ClientProvider>(context, listen: false)
        .connect(widget.info.ip.address, widget.info.port);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.read<ClientProvider>();
    if (_clientProvider != provider) {
      _clientProvider?.removeListener(_onConnectionChange);
      _clientProvider = provider;
      _clientProvider!.addListener(_onConnectionChange);
    }
  }

  void _onConnectionChange() {
    if (_handled || !mounted) return;

    if (!_clientProvider!.connected && !_clientProvider!.connecting) {
      _handled = true;
      Fluttertoast.showToast(
        msg: "Disconnected from ${widget.info.name}.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor:
            Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.8),
        textColor: Theme.of(context).colorScheme.error,
        fontSize: 16.0,
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    } else if (_clientProvider!.authorized) {
      _handled = true;
      Navigator.of(context).pop();
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (context) => Interact(name: widget.info.name)),
      );
    }
  }

  @override
  void dispose() {
    _clientProvider?.removeListener(_onConnectionChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClientProvider>(
      builder: (context, clientProvider, _) {
        return Center(
          child: SizedBox(
            width: !clientProvider.connecting && clientProvider.connected
                ? null
                : 120,
            height: !clientProvider.connecting && clientProvider.connected
                ? null
                : 120,
            child: AlertDialog(
              alignment: Alignment.center,
              contentPadding: EdgeInsets.zero,
              insetPadding: EdgeInsets.zero,
              content: !clientProvider.connecting && clientProvider.connected
                  ? Padding(
                      padding: const EdgeInsetsGeometry.directional(
                        top: 20,
                        start: 20,
                        end: 20,
                        bottom: 20,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        spacing: 12,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: ShapeDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: MaterialShapeBorder(
                                shape: MaterialShapes.arrow,
                              ),
                            ),
                          ),
                          Text(
                            "Authorize ${widget.info.name}",
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          TextField(
                            controller: code,
                            textAlign: TextAlign.center,
                            maxLength: 4,
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: "PIN",
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            spacing: 8,
                            children: [
                              TextButton(
                                child: const Text('Cancel'),
                                onPressed: () {
                                  _clientProvider!.disconnect();
                                  Navigator.of(context).pop();
                                },
                              ),
                              FilledButton(
                                child: const Text('Confirm'),
                                onPressed: () {
                                  if (code.text.length != 4) {
                                    Fluttertoast.showToast(
                                      msg: "4 digit PIN required.",
                                      toastLength: Toast.LENGTH_SHORT,
                                      gravity: ToastGravity.BOTTOM,
                                      timeInSecForIosWeb: 1,
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .errorContainer
                                          .withValues(alpha: 0.8),
                                      textColor:
                                          Theme.of(context).colorScheme.error,
                                      fontSize: 16.0,
                                    );
                                    return;
                                  }
                                  clientProvider.authorize(code.text);
                                },
                              ),
                            ],
                          )
                        ],
                      ),
                    )
                  : Center(
                      child: SizedBox(
                        width: 80,
                        height: 80,
                        child: ExpressiveLoadingIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
