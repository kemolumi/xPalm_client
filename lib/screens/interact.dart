import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:xpalm_client/components/ping_display.dart';
import '../client_provider.dart';
import 'package:provider/provider.dart';

class Interact extends StatefulWidget {
  final String name;
  const Interact({
    super.key,
    required this.name,
  });

  @override
  State<StatefulWidget> createState() => _InteractState();
}

class _InteractState extends State<Interact> {
  ClientProvider? _clientProvider;

  @override
  void initState() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.initState();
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
    if (!_clientProvider!.authorized && mounted) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _clientProvider?.removeListener(_onConnectionChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size screen = MediaQuery.of(context).size;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: JoyStickCustom(
                  position: ControllerJoystick.Left,
                ),
              ),
              const Align(
                alignment: Alignment.centerRight,
                child: JoyStickCustom(
                  position: ControllerJoystick.Right,
                  showArea: false,
                  divisionFactor: 5,
                ),
              ),
              const Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: KeyPadButton(
                    input: ControllerButton.LeftThumb,
                    height: 30,
                    width: 30,
                    borderRadius: 15,
                  ),
                ),
              ),
              const Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: KeyPadButton(
                    input: ControllerButton.RightThumb,
                    height: 30,
                    width: 30,
                    borderRadius: 15,
                  ),
                ),
              ),
              Positioned(
                bottom: screen.height / 2.5 + screen.height / 15 + 10,
                left: screen.height / 15 + 5,
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  KeyPadButton(
                    height: 70,
                    width: 70,
                    input: ControllerTrigger.Left,
                    text: "LT",
                  ),
                  SizedBox(width: 16),
                  KeyPadButton(
                    height: 70,
                    width: 70,
                    input: ControllerButton.LeftShoulder,
                    text: "LB",
                  ),
                ]),
              ),
              Positioned(
                bottom: screen.height / 2.5 + screen.height / 15 + 70,
                right: screen.height / 15 + 10,
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  KeyPadButton(
                    height: 70,
                    width: 70,
                    input: ControllerTrigger.Right,
                    text: "RT",
                  ),
                  SizedBox(width: 16),
                  KeyPadButton(
                    height: 70,
                    width: 70,
                    input: ControllerButton.RightShoulder,
                    text: "RB",
                  )
                ]),
              ),
              const Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KeyPadButton(
                          height: 32,
                          width: 32,
                          input: ControllerButton.Back,
                          icon: Icon(
                            Icons.web_asset,
                          ),
                        ),
                        SizedBox(width: 32),
                        GuideButton(),
                        SizedBox(width: 32),
                        KeyPadButton(
                          height: 32,
                          width: 32,
                          input: ControllerButton.Start,
                          icon: Icon(
                            Icons.menu,
                          ),
                        ),
                      ]),
                ),
              ),
              Positioned(
                left: screen.height / 2.5 + screen.height / 15 + 10,
                bottom: screen.height / 15,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    KeyPadButton(
                      height: 60,
                      width: 60,
                      input: ControllerButton.Up,
                      text: "↑",
                    ),
                    SizedBox(width: 12),
                    KeyPadButton(
                      height: 60,
                      width: 60,
                      input: ControllerButton.Left,
                      text: "←",
                    ),
                    SizedBox(width: 12),
                    KeyPadButton(
                      height: 60,
                      width: 60,
                      input: ControllerButton.Right,
                      text: "→",
                    ),
                    SizedBox(width: 12),
                    KeyPadButton(
                      height: 60,
                      width: 60,
                      input: ControllerButton.Down,
                      text: "↓",
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: EdgeInsets.all(screen.height / 15),
                  child: KeyPadButton(
                    height: screen.height / 3,
                    width: screen.height / 3,
                    borderRadius: screen.height / 3,
                    input: ControllerButton.A,
                    color: Colors.green,
                    strength: 15,
                    text: "A",
                  ),
                ),
              ),
              Positioned(
                right: screen.height / 3 - screen.height / 15 - 60,
                bottom: screen.height / 3 + screen.height / 15 + 10,
                child: const KeyPadButton(
                  height: 70,
                  width: 70,
                  borderRadius: 35,
                  input: ControllerButton.B,
                  color: Colors.red,
                  text: "B",
                ),
              ),
              Positioned(
                right: screen.height / 3 - screen.height / 15 + 45,
                bottom: screen.height / 3 + screen.height / 15 - 35,
                child: const KeyPadButton(
                  height: 70,
                  width: 70,
                  borderRadius: 35,
                  input: ControllerButton.Y,
                  color: Colors.yellow,
                  text: "Y",
                ),
              ),
              Positioned(
                right: screen.height / 3 - screen.height / 15 + 60,
                bottom: screen.height / 15,
                child: const KeyPadButton(
                  height: 70,
                  width: 70,
                  borderRadius: 35,
                  input: ControllerButton.X,
                  color: Colors.blue,
                  text: "X",
                ),
              ),
              const Align(
                alignment: Alignment.bottomCenter,
                child: PingDisplay(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class JoyStickCustom extends StatefulWidget {
  final ControllerJoystick position;
  final bool showArea;
  final double divisionFactor;

  const JoyStickCustom(
      {super.key,
      required this.position,
      this.showArea = true,
      this.divisionFactor = 2.5});

  @override
  State<StatefulWidget> createState() => _JoyStickCustomState();
}

class _JoyStickCustomState extends State<JoyStickCustom> {
  Timer? _timer;
  Offset? whilePan;
  Offset? beginPan;

  @override
  Widget build(BuildContext context) {
    Size screen = MediaQuery.of(context).size;

    return Consumer<ClientProvider>(
        builder: (context, clientProvider, _) => GestureDetector(
              onPanDown: (details) => setState(() {
                beginPan = details.localPosition;
                _timer = Timer.periodic(
                    Duration(
                      microseconds:
                          (1000000 / clientProvider.joystickPollingRate)
                              .toInt(),
                    ), (_) {
                  final sendPan = whilePan;
                  if (sendPan != null) {
                    double currentX = (sendPan.dx - beginPan!.dx) /
                        (screen.height / (widget.divisionFactor * 2));
                    double currentY = (sendPan.dy - beginPan!.dy) /
                        (screen.height / (widget.divisionFactor * 2));

                    double radius = sqrt(pow(currentX, 2) + pow(currentY, 2));

                    if (radius > 1) {
                      currentX /= radius;
                      currentY /= radius;
                    }

                    clientProvider.sendJoystick(widget.position,
                        (currentX * 32767).floor(), (currentY * 32767).floor());
                  }
                });
              }),
              onPanUpdate: (details) => whilePan = details.localPosition,
              onPanEnd: (_) => setState(() {
                _timer?.cancel();
                _timer = null;
                whilePan = null;
                beginPan = null;

                clientProvider.sendJoystick(widget.position, 0, 0);
              }),
              child: Container(
                color: Theme.of(context).colorScheme.surface,
                height: screen.height,
                width: screen.width / 2,
                child: Stack(
                  children: [
                    Positioned(
                      bottom: beginPan != null
                          ? screen.height -
                              beginPan!.dy -
                              screen.height / (widget.divisionFactor * 2)
                          : screen.height / 15,
                      left: widget.position == ControllerJoystick.Left
                          ? beginPan != null
                              ? beginPan!.dx -
                                  screen.height / (widget.divisionFactor * 2)
                              : screen.height / 15
                          : null,
                      right: widget.position == ControllerJoystick.Right
                          ? beginPan != null
                              ? -beginPan!.dx +
                                  screen.height / widget.divisionFactor * 2
                              : screen.height / 15
                          : null,
                      child: Container(
                        width: screen.height / widget.divisionFactor,
                        height: screen.height / widget.divisionFactor,
                        decoration: BoxDecoration(
                            border: widget.showArea
                                ? Border.all(color: Colors.white)
                                : null,
                            borderRadius: BorderRadius.circular(
                                screen.height / widget.divisionFactor)),
                      ),
                    )
                  ],
                ),
              ),
            ));
  }
}

class GuideButton extends StatelessWidget {
  const GuideButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ClientProvider>(
      builder: (context, clientProvider, _) => Listener(
        onPointerDown: (_) {
          clientProvider.sendKey(ControllerButton.Guide, KeyAction.press);
          HapticFeedback.lightImpact();
        },
        onPointerUp: (_) => Provider.of<ClientProvider>(
          context,
          listen: false,
        ).sendKey(
          ControllerButton.Guide,
          KeyAction.release,
        ),
        child: const Image(
          image: AssetImage("assets/logo.png"),
          width: 60,
          height: 60,
        ),
      ),
    );
  }
}

class KeyPadButton extends StatelessWidget {
  final Icon? icon;
  final String? text;
  final dynamic input;
  final double height;
  final double width;
  final Color? color;
  final double? borderRadius;
  final int strength;
  const KeyPadButton({
    super.key,
    required this.input,
    required this.height,
    required this.width,
    this.icon,
    this.text,
    this.color,
    this.borderRadius,
    this.strength = 5,
  });

  @override
  Widget build(BuildContext context) {
    ColorScheme scheme = Theme.of(context).colorScheme;

    return Consumer<ClientProvider>(
      builder: (context, clientProvider, _) => Listener(
        onPointerDown: (_) {
          input.runtimeType == ControllerButton
              ? clientProvider.sendKey(input, KeyAction.press)
              : clientProvider.sendTrigger(input, 255);
          HapticFeedback.lightImpact();
        },
        onPointerUp: (_) => input.runtimeType == ControllerButton
            ? clientProvider.sendKey(input, KeyAction.release)
            : clientProvider.sendTrigger(input, 0),
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            border: Border.all(color: color ?? scheme.primary),
            borderRadius: BorderRadius.circular(borderRadius ?? 12),
          ),
          child: Stack(children: [
            Align(
              alignment: Alignment.center,
              child: Text(
                text ?? "",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: icon ?? Container(),
            ),
          ]),
        ),
      ),
    );
  }
}
