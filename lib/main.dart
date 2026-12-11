
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

const green = Color(0xFF39FF14);
const bg = Color(0xFF080B08);

void main() {
  runApp(const NoirBoost());
}

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: FireOverlay(),
  ));
}

class NoirBoost extends StatelessWidget {
  const NoirBoost({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(primary: green),
      ),
      home: const ControlHome(),
    );
  }
}

class ControlHome extends StatefulWidget {
  const ControlHome({super.key});

  @override
  State<ControlHome> createState() => _ControlHomeState();
}

class _ControlHomeState extends State<ControlHome>
    with WidgetsBindingObserver {
  bool active = false;
  bool permission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refreshStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshStatus();
    }
  }

  Future<void> refreshStatus() async {
    final p = await FlutterOverlayWindow.isPermissionGranted();
    final a = await FlutterOverlayWindow.isActive();

    if (mounted) {
      setState(() {
        permission = p;
        active = a;
      });
    }
  }

  Future<void> toggleOverlay(bool value) async {
    if (value) {
      permission = await FlutterOverlayWindow.isPermissionGranted();

      if (!permission) {
        final result =
            await FlutterOverlayWindow.requestPermission();
        permission = result ?? false;
      }

      if (!permission) {
        await refreshStatus();
        return;
      }

      await FlutterOverlayWindow.showOverlay(
        width: 90,
        height: 90,
        enableDrag: true,
        overlayTitle: 'NOIR BOOST',
        overlayContent: 'Visual control panel active',
      );
    } else {
      await FlutterOverlayWindow.closeOverlay();
    }

    await refreshStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NOIR BOOST',
          style: TextStyle(
            color: green,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(22),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF141B14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: green.withOpacity(.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.gamepad, color: green, size: 55),
              const SizedBox(height: 15),
              const Text(
                'FLOATING BUTTON',
                style: TextStyle(
                  color: green,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                active ? 'Overlay is ON' : 'Overlay is OFF',
                style: const TextStyle(color: Colors.white60),
              ),
              Switch(
                value: active,
                activeColor: green,
                onChanged: toggleOverlay,
              ),
              const Text(
                'Manage your visual overlay from its floating panel.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FireOverlay extends StatefulWidget {
  const FireOverlay({super.key});

  @override
  State<FireOverlay> createState() => _FireOverlayState();
}

class _FireOverlayState extends State<FireOverlay> {
  bool expanded = false;
  bool locked = false;
  double buttonSize = 86;

  Future<void> togglePanel() async {
    setState(() => expanded = !expanded);

    await FlutterOverlayWindow.resizeOverlay(
      expanded ? 280 : buttonSize.round(),
      expanded ? 380 : buttonSize.round(),
      !locked,
    );
  }

  Future<void> toggleLock() async {
    setState(() => locked = !locked);

    await FlutterOverlayWindow.resizeOverlay(
      expanded ? 280 : buttonSize.round(),
      expanded ? 380 : buttonSize.round(),
      !locked,
    );
  }

  Future<void> closePanel() async {
    await FlutterOverlayWindow.closeOverlay();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: expanded
            ? Container(
                width: 250,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF101810),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: green, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'NOIR CONTROLS',
                          style: TextStyle(
                            color: green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: togglePanel,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: green,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: buttonSize,
                      height: buttonSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: green.withOpacity(.20),
                        border: Border.all(color: green, width: 2),
                      ),
                      child: const Icon(
                        Icons.gamepad,
                        color: green,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Size: ${buttonSize.round()}',
                      style: const TextStyle(color: Colors.white),
                    ),
                    Slider(
                      value: buttonSize,
                      min: 55,
                      max: 150,
                      activeColor: green,
                      onChanged: (value) {
                        setState(() => buttonSize = value);
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: toggleLock,
                      icon: Icon(
                        locked ? Icons.lock : Icons.lock_open,
                        color: green,
                      ),
                      label: Text(
                        locked ? 'UNLOCK POSITION' : 'LOCK POSITION',
                        style: const TextStyle(color: green),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: togglePanel,
                      icon: const Icon(
                        Icons.visibility_off,
                        color: green,
                      ),
                      label: const Text(
                        'HIDE PANEL',
                        style: TextStyle(color: green),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: closePanel,
                      icon: const Icon(
                        Icons.close,
                        color: Colors.redAccent,
                      ),
                      label: const Text(
                        'CLOSE OVERLAY',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ],
                ),
              )
            : GestureDetector(
                onTap: togglePanel,
                child: Container(
                  width: buttonSize,
                  height: buttonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF172317),
                    border: Border.all(color: green, width: 2),
                  ),
                  child: const Icon(
                    Icons.gamepad,
                    color: green,
                    size: 34,
                  ),
                ),
              ),
      ),
    );
  }
}

cat lib/main.dart
