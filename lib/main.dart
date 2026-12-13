import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  int selectedTab = 0;
  bool permission = false;
  bool active = false;
  StreamSubscription<dynamic>? overlaySubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refreshStatus();
    overlaySubscription = FlutterOverlayWindow.overlayListener.listen(
      (event) => handleOverlayCommand(event),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    overlaySubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refreshStatus();
  }

  Future<void> handleOverlayCommand(dynamic event) async {
    if (event is! Map) return;

    final action = event['action'];
    final enabled = event['enabled'] == true;
    const channel = MethodChannel('noir_boost/crosshair');

    try {
      if (action == 'crosshair') {
        if (enabled) {
          final prefs = await SharedPreferences.getInstance();
          await channel.invokeMethod('start', {
            'design': prefs.getInt('crosshair_design') ?? 0,
            'color': prefs.getInt('crosshair_color') == null
                ? 0xFF39FF14
                : [
                    0xFF39FF14, 0xFFFF3030, 0xFF00E5FF,
                    0xFFFFFF00, 0xFFFFFFFF, 0xFFB266FF, 0xFFFF9800
                  ][(prefs.getInt('crosshair_color') ?? 0).clamp(0, 6)],
            'opacity': prefs.getDouble('crosshair_opacity') ?? 1.0,
            'size': prefs.getDouble('crosshair_size') ?? 55.0,
            'thickness': prefs.getDouble('crosshair_thickness') ?? 2.0,
          });
        } else {
          await channel.invokeMethod('stop');
        }
      } else if (action == 'fire') {
        await const MethodChannel('noir_boost/fire_button')
            .invokeMethod(enabled ? 'fireStart' : 'fireStop');
      }
    } catch (e) {
      debugPrint('Overlay command error: $e');
    }
  }

  Future<void> refreshStatus() async {
    final p = await FlutterOverlayWindow.isPermissionGranted();
    final a = await FlutterOverlayWindow.isActive();
    if (!mounted) return;
    setState(() {
      permission = p;
      active = a;
    });
  }

  Future<void> showPanel() async {
    permission = await FlutterOverlayWindow.isPermissionGranted();

    if (!permission) {
      final result = await FlutterOverlayWindow.requestPermission();
      permission = result ?? false;
    }

    if (!permission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Overlay permission is required')),
        );
      }
      return;
    }

    await FlutterOverlayWindow.showOverlay(
      width: 90,
      height: 90,
      enableDrag: true,
      overlayTitle: 'NOIR BOOST',
      overlayContent: 'GAME BOOST TOOLS',
    );

    await refreshStatus();
  }

  Widget sectionCard(IconData icon, String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141B14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: green.withOpacity(.35)),
      ),
      child: Column(
        children: [
          Icon(icon, color: green, size: 42),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                color: green,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: 8),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60)),
        ],
      ),
    );
  }

  Widget buildDevice() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        sectionCard(Icons.phone_android, 'YOUR DEVICE',
            'Device information and system details.'),
      ],
    );
  }

  Widget buildSensitivity() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        sectionCard(Icons.tune, 'SENSITIVITY',
            'Sensitivity settings will be added here.'),
      ],
    );
  }

  Widget buildTools() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        sectionCard(Icons.dashboard_customize, 'GAME BOOST TOOLS',
            'Open the floating panel to access your visual tools.'),
        const SizedBox(height: 22),
        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: showPanel,
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.black,
            ),
            child: const Text(
              'SHOW PANEL',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          active ? 'Floating panel is active' : 'Floating panel is hidden',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white54),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CrosshairDesigner(),
              ),
            );
          },
          icon: const Icon(Icons.center_focus_strong, color: green),
          label: const Text('CROSSHAIR DESIGNER',
              style: TextStyle(color: green)),
        ),
      ],
    );
  }

  Widget buildAbout() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        sectionCard(Icons.info_outline, 'ABOUT NOIR BOOST',
            'NOIR BOOST by Wani Irfan. Visual customization tools.'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildDevice(),
      buildSensitivity(),
      buildTools(),
      buildAbout(),
    ];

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
      body: pages[selectedTab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        onTap: (index) => setState(() => selectedTab = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF101810),
        selectedItemColor: green,
        unselectedItemColor: Colors.white54,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.phone_android),
            label: 'Your Device',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.tune),
            label: 'Sensitivity',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_customize),
            label: 'Tools',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            label: 'About',
          ),
        ],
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
  bool crosshairEnabled = false;
  bool fireEnabled = false;

  Future<void> sendCommand(String action, bool enabled) async {
    await FlutterOverlayWindow.shareData({
      'action': action,
      'enabled': enabled,
    });
  }

  Future<void> toggleCrosshair(bool value) async {
    setState(() => crosshairEnabled = value);
    await sendCommand('crosshair', value);
  }

  Future<void> toggleFire(bool value) async {
    setState(() => fireEnabled = value);
    await sendCommand('fire', value);
  }

  Future<void> togglePanel() async {
    setState(() => expanded = !expanded);
    await FlutterOverlayWindow.resizeOverlay(
      expanded ? 280 : 90,
      expanded ? 340 : 90,
      true,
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
                width: 260,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF101810),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: green, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'GAME BOOST TOOLS',
                          style: TextStyle(
                            color: green,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        IconButton(
                          onPressed: togglePanel,
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: green),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Crosshair',
                          style: TextStyle(color: Colors.white)),
                      value: crosshairEnabled,
                      activeColor: green,
                      onChanged: toggleCrosshair,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Fire Button (Visual)',
                          style: TextStyle(color: Colors.white)),
                      value: fireEnabled,
                      activeColor: green,
                      onChanged: toggleFire,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: closePanel,
                      icon: const Icon(Icons.close, color: green),
                      label: const Text('CLOSE PANEL',
                          style: TextStyle(color: green)),
                    ),
                  ],
                ),
              )
            : GestureDetector(
                onTap: togglePanel,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF172317),
                    border: Border.all(color: green, width: 2),
                  ),
                  child: const Icon(Icons.gamepad, color: green, size: 34),
                ),
              ),
      ),
    );
  }
}

class CrosshairDesigner extends StatefulWidget {
  const CrosshairDesigner({super.key});

  @override
  State<CrosshairDesigner> createState() => _CrosshairDesignerState();
}

class _CrosshairDesignerState extends State<CrosshairDesigner> {
  static const MethodChannel crosshairChannel =
      MethodChannel('noir_boost/crosshair');

  bool liveEnabled = false;
  static const List<Color> colors = [
    Color(0xFF39FF14),
    Color(0xFFFF3030),
    Color(0xFF00E5FF),
    Color(0xFFFFFF00),
    Color(0xFFFFFFFF),
    Color(0xFFB266FF),
    Color(0xFFFF9800),
  ];

  static const List<String> designs = [
    'Classic',
    'Dot',
    'Circle',
    'Circle +',
    'Four Dots',
    'Tactical',
    'Plus',
  ];

  int design = 0;
  int colorIndex = 0;
  double opacity = 1.0;
  double crosshairSize = 55;
  double thickness = 2;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      design = prefs.getInt('crosshair_design') ?? 0;
      colorIndex = prefs.getInt('crosshair_color') ?? 0;
      opacity = prefs.getDouble('crosshair_opacity') ?? 1.0;
      crosshairSize = prefs.getDouble('crosshair_size') ?? 55;
      thickness = prefs.getDouble('crosshair_thickness') ?? 2;
      loading = false;
    });
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('crosshair_design', design);
    await prefs.setInt('crosshair_color', colorIndex);
    await prefs.setDouble('crosshair_opacity', opacity);
    await prefs.setDouble('crosshair_size', crosshairSize);
    await prefs.setDouble('crosshair_thickness', thickness);
  }

  Future<bool> syncOverlay(String action) async {
    try {
      if (action == 'stop') {
        await crosshairChannel.invokeMethod('stop');
      } else {
        await crosshairChannel.invokeMethod(action, {
          'design': design,
          'color': colors[colorIndex].value,
          'opacity': opacity,
          'size': crosshairSize,
          'thickness': thickness,
        });
      }
      return true;
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Crosshair error')),
        );
      }
      return false;
    }
  }

  Future<void> toggleLive(bool enabled) async {
    if (enabled) {
      var permitted = await FlutterOverlayWindow.isPermissionGranted();
      if (!permitted) {
        await FlutterOverlayWindow.requestPermission();
        permitted = await FlutterOverlayWindow.isPermissionGranted();
      }

      if (!permitted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Overlay permission is required')),
          );
        }
        return;
      }
    }

    final success = await syncOverlay(enabled ? 'start' : 'stop');
    if (success && mounted) {
      setState(() => liveEnabled = enabled);
    }
  }

  void update(VoidCallback change) {
    setState(change);
    saveSettings();
    if (liveEnabled) {
      syncOverlay('update');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = colors[colorIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CROSSHAIR DESIGNER',
          style: TextStyle(
            color: green,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            fontSize: 17,
          ),
        ),
        iconTheme: const IconThemeData(color: green),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: green))
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Container(
                  height: 210,
                  decoration: BoxDecoration(
                    color: const Color(0xFF141B14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: green.withOpacity(.4)),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Text(
                        'PREVIEW',
                        style: TextStyle(
                          color: Colors.white24,
                          fontSize: 12,
                          letterSpacing: 3,
                        ),
                      ),
                      CustomPaint(
                        size: const Size(160, 160),
                        painter: CrosshairPainter(
                          design: design,
                          color: selectedColor,
                          opacity: opacity,
                          crosshairSize: crosshairSize,
                          thickness: thickness,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'SHOW LIVE CROSSHAIR',
                    style: TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    liveEnabled
                        ? 'Crosshair overlay is active'
                        : 'Show crosshair over other apps',
                    style: const TextStyle(color: Colors.white54),
                  ),
                  value: liveEnabled,
                  activeColor: green,
                  onChanged: toggleLive,
                ),
                const SizedBox(height: 24),
                const Text(
                  'DESIGN STYLE',
                  style: TextStyle(color: green, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(designs.length, (i) {
                    return ChoiceChip(
                      label: Text(designs[i]),
                      selected: design == i,
                      selectedColor: green.withOpacity(.25),
                      labelStyle: TextStyle(
                        color: design == i ? green : Colors.white70,
                      ),
                      onSelected: (_) => update(() => design = i),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                const Text(
                  'PRESET COLORS',
                  style: TextStyle(color: green, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 16,
                  runSpacing: 14,
                  children: List.generate(colors.length, (i) {
                    return GestureDetector(
                      onTap: () => update(() => colorIndex = i),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: colors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorIndex == i ? Colors.white : Colors.white24,
                            width: colorIndex == i ? 3 : 1,
                          ),
                        ),
                        child: colorIndex == i
                            ? const Icon(Icons.check, size: 19, color: Colors.black)
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                Text('OPACITY: ${(opacity * 100).round()}%',
                    style: const TextStyle(color: Colors.white)),
                Slider(
                  value: opacity,
                  min: .1,
                  max: 1,
                  divisions: 9,
                  activeColor: green,
                  onChanged: (v) => update(() => opacity = v),
                ),
                Text('SIZE: ${crosshairSize.round()}',
                    style: const TextStyle(color: Colors.white)),
                Slider(
                  value: crosshairSize,
                  min: 20,
                  max: 100,
                  activeColor: green,
                  onChanged: (v) => update(() => crosshairSize = v),
                ),
                Text('LINE THICKNESS: ${thickness.toStringAsFixed(1)}',
                    style: const TextStyle(color: Colors.white)),
                Slider(
                  value: thickness,
                  min: 1,
                  max: 6,
                  divisions: 10,
                  activeColor: green,
                  onChanged: (v) => update(() => thickness = v),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Your design settings are saved automatically.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54),
                ),
              ],
            ),
    );
  }
}

class CrosshairPainter extends CustomPainter {
  final int design;
  final Color color;
  final double opacity;
  final double crosshairSize;
  final double thickness;

  CrosshairPainter({
    required this.design,
    required this.color,
    required this.opacity,
    required this.crosshairSize,
    required this.thickness,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = crosshairSize / 2;

    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    void line(double x1, double y1, double x2, double y2) {
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }

    switch (design) {
      case 0:
        line(cx - r, cy, cx - 5, cy);
        line(cx + 5, cy, cx + r, cy);
        line(cx, cy - r, cx, cy - 5);
        line(cx, cy + 5, cx, cy + r);
        break;
      case 1:
        line(cx - r, cy, cx - 5, cy);
        line(cx + 5, cy, cx + r, cy);
        line(cx, cy - r, cx, cy - 5);
        line(cx, cy + 5, cx, cy + r);
        canvas.drawCircle(Offset(cx, cy), thickness * 1.5, paint..style = PaintingStyle.fill);
        break;
      case 2:
        canvas.drawCircle(Offset(cx, cy), r * .65, paint);
        break;
      case 3:
        canvas.drawCircle(Offset(cx, cy), r * .65, paint);
        line(cx - r, cy, cx - r * .65, cy);
        line(cx + r * .65, cy, cx + r, cy);
        line(cx, cy - r, cx, cy - r * .65);
        line(cx, cy + r * .65, cx, cy + r);
        break;
      case 4:
        for (final dx in [-1.0, 1.0]) {
          for (final dy in [-1.0, 1.0]) {
            canvas.drawCircle(
              Offset(cx + dx * r * .55, cy + dy * r * .55),
              thickness * 1.5,
              paint..style = PaintingStyle.fill,
            );
          }
        }
        break;
      case 5:
        final d = r * .65;
        line(cx - d, cy - d, cx - d, cy - d * .35);
        line(cx - d, cy - d, cx - d * .35, cy - d);
        line(cx + d, cy - d, cx + d, cy - d * .35);
        line(cx + d, cy - d, cx + d * .35, cy - d);
        line(cx - d, cy + d, cx - d, cy + d * .35);
        line(cx - d, cy + d, cx - d * .35, cy + d);
        line(cx + d, cy + d, cx + d, cy + d * .35);
        line(cx + d, cy + d, cx + d * .35, cy + d);
        break;
          case 6:
        line(cx - r, cy, cx + r, cy);
        line(cx, cy - r, cx, cy + r);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CrosshairPainter oldDelegate) {
    return design != oldDelegate.design ||
        color != oldDelegate.color ||
        opacity != oldDelegate.opacity ||
        crosshairSize != oldDelegate.crosshairSize ||
        thickness != oldDelegate.thickness;
  }
}
