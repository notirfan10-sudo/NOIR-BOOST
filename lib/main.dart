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
      home: const FireDesigner(),
    );
  }
}

class FireDesigner extends StatefulWidget {
  const FireDesigner({super.key});

  @override
  State<FireDesigner> createState() => _FireDesignerState();
}

class _FireDesignerState extends State<FireDesigner> {
  bool active = false;
  bool permission = false;
  bool hidden = false;
  double size = 90;

  @override
  void initState() {
    super.initState();
    checkPermission();
  }

  Future<void> checkPermission() async {
    final result =
        await FlutterOverlayWindow.isPermissionGranted();
    if (mounted) setState(() => permission = result);
  }

  Future<void> askPermission() async {
    final result =
        await FlutterOverlayWindow.requestPermission();
    if (mounted) setState(() => permission = result ?? false);
  }

  Future<void> startOverlay() async {
    if (!permission) {
      await askPermission();
      if (!permission) return;
    }

    await FlutterOverlayWindow.showOverlay(
      width: size.round(),
      height: size.round(),
      enableDrag: true,
      overlayTitle: 'NOIR BOOST',
      overlayContent: 'Fire Button visual overlay active',
    );

    if (mounted) {
      setState(() {
        active = true;
        hidden = false;
      });
    }
  }

  Future<void> hideOverlay() async {
    await FlutterOverlayWindow.setOverlayVisible(visible: false);
    if (mounted) setState(() => hidden = true);
  }

  Future<void> showOverlay() async {
    await FlutterOverlayWindow.setOverlayVisible(visible: true);
    if (mounted) setState(() => hidden = false);
  }

  Future<void> stopOverlay() async {
    await FlutterOverlayWindow.closeOverlay();
    if (mounted) {
      setState(() {
        active = false;
        hidden = false;
      });
    }
  }

  Future<void> changeSize(double value) async {
    setState(() => size = value);
    if (active) {
      await FlutterOverlayWindow.resizeOverlay(
        value.round(),
        value.round(),
        true,
      );
    }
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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'FIRE BUTTON DESIGNER',
            style: TextStyle(
              color: green,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Customize your floating visual button.',
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 30),
          Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: green.withOpacity(.22),
                border: Border.all(color: green, width: 2),
              ),
              child: const Center(
                child: Icon(Icons.gamepad, color: green, size: 35),
              ),
            ),
          ),
          const SizedBox(height: 25),
          Text('Button size: ${size.round()}'),
          Slider(
            value: size,
            min: 55,
            max: 150,
            activeColor: green,
            onChanged: changeSize,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: permission ? startOverlay : askPermission,
            child: Text(
              permission ? 'START FLOATING BUTTON' : 'ALLOW OVERLAY PERMISSION',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: active
                ? (hidden ? showOverlay : hideOverlay)
                : null,
            child: Text(hidden ? 'SHOW BUTTON' : 'HIDE BUTTON'),
          ),
          OutlinedButton(
            onPressed: active ? stopOverlay : null,
            child: const Text('STOP OVERLAY'),
          ),
          const SizedBox(height: 15),
          Text(
            active
                ? (hidden ? 'Overlay hidden' : 'Overlay running')
                : 'Overlay stopped',
            textAlign: TextAlign.center,
            style: const TextStyle(color: green),
          ),
          const SizedBox(height: 15),
          const Text(
            'This is a visual overlay only. It does not tap or control game buttons.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class FireOverlay extends StatelessWidget {
  const FireOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return const Material(
      color: Colors.transparent,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0x5539FF14),
            border: Border.fromBorderSide(
              BorderSide(color: green, width: 2),
            ),
          ),
          child: SizedBox(
            width: 86,
            height: 86,
            child: Center(
              child: Icon(
                Icons.gamepad,
                color: green,
                size: 34,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
