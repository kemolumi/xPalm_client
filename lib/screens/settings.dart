import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../client_provider.dart';
import '../components/settings_group.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<StatefulWidget> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  late ClientProvider clientProvider;

  late final TextEditingController _deviceNameController;

  @override
  void initState() {
    super.initState();
    clientProvider = Provider.of<ClientProvider>(context, listen: false);
    _deviceNameController =
        TextEditingController(text: clientProvider.deviceName);
  }

  @override
  void dispose() {
    clientProvider.disconnect();
    _deviceNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClientProvider>(
      builder: (context, clientProvider, _) {
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text("Settings")),
              SliverPadding(
                padding: const EdgeInsetsGeometry.symmetric(horizontal: 8),
                sliver: SettingsGroup(
                  title: "General",
                  tiles: [
                    SettingsTile(
                      icon: Icons.person,
                      iconShape: MaterialShapeBorder(
                        shape: MaterialShapes.pill,
                      ),
                      title: "Device name",
                      subtitle: "Display name on Ctrlctrl host",
                      below: TextFormField(
                        controller: _deviceNameController,
                        autovalidateMode: AutovalidateMode.always,
                        validator: (value) {
                          if (value == null) return null;

                          if (const Utf8Encoder().convert(value).length > 148) {
                            return "Name too heavy! Rejected! >:3";
                          }

                          return null;
                        },
                        onChanged: clientProvider.setDeviceName,
                        decoration: InputDecoration(
                          hint: Text(
                            "Unnamed Device",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.games,
                      iconShape: MaterialShapeBorder(
                        shape: MaterialShapes.arch,
                      ),
                      title: "Joystick polling rate",
                      subtitle:
                          "Times per second the joystick sends update to Ctrlctrl host",
                      below: Slider(
                        value: clientProvider.joystickPollingRate.toDouble(),
                        min: 1,
                        max: WidgetsBinding.instance.platformDispatcher.views
                            .first.display.refreshRate
                            .round()
                            .toDouble(),
                        divisions: 10,
                        label: clientProvider.joystickPollingRate.toString(),
                        onChanged: (value) {
                          clientProvider.setJoystickPollingRate(
                            value.toInt(),
                          );
                        },
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.vibration,
                      iconShape: MaterialShapeBorder(
                        shape: MaterialShapes.slanted,
                      ),
                      title: "Vibration",
                      subtitle: "Allows Ctrlctrl host to vibrate the device",
                      trailing: Switch(
                        value: clientProvider.vibration,
                        onChanged: clientProvider.setVibration,
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsGeometry.symmetric(horizontal: 8),
                sliver: SettingsGroup(
                  title: "Information",
                  tiles: [
                    SettingsTile(
                      icon: Icons.description_outlined,
                      iconShape: MaterialShapeBorder(
                        shape: MaterialShapes.clover4Leaf,
                      ),
                      title: "Open Source licenses",
                    ),
                    SettingsTile(
                      icon: Icons.info_outline,
                      iconShape: MaterialShapeBorder(
                        shape: MaterialShapes.clover8Leaf,
                      ),
                      title: "About",
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
