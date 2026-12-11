import 'package:flutter/material.dart';

void main() => runApp(const NoirBoost());

const green = Color(0xFF39FF14);
const bg = Color(0xFF080B08);

class NoirBoost extends StatelessWidget {
  const NoirBoost({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NOIR BOOST',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: green,
          secondary: green,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: const Text(
          'NOIR BOOST',
          style: TextStyle(
            color: green,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: const [
          Icon(Icons.settings, color: green),
          SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'WELCOME, GAMER',
            style: TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 8),
          const Text(
            'PLAY SMARTER.',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: green,
            ),
          ),
          const Text(
            'PERFORM BETTER.',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF141B14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: green.withOpacity(.5)),
            ),
            child: const Column(
              children: [
                Icon(Icons.bolt, color: green, size: 55),
                SizedBox(height: 8),
                Text(
                  'NOIR GAMING HUB',
                  style: TextStyle(
                    color: green,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Your gaming tools, one place.',
                  style: TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'GAMING TOOLS',
            style: TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 12),
          tool(Icons.phone_android, 'Device Information',
              'View your device details'),
          tool(Icons.tune, 'Sensitivity',
              'Explore recommended profiles'),
          tool(Icons.gps_fixed, 'Crosshair',
              'Customize crosshair appearance'),
          tool(Icons.gamepad, 'Fire Button',
              'Customize button appearance'),
          tool(Icons.speed, 'Performance',
              'Monitor available device metrics'),
          tool(Icons.info_outline, 'About NOIR BOOST',
              'Developed & owned by Wani Irfan'),
          const SizedBox(height: 25),
          const Center(
            child: Text(
              '"Stay focused. Play smart. Keep improving."',
              textAlign: TextAlign.center,
              style: TextStyle(color: green, fontSize: 13),
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'NOIR BOOST • BY WANI IRFAN',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget tool(IconData icon, String title, String subtitle) {
    return Card(
      color: const Color(0xFF141B14),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: green, size: 28),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios,
            color: green, size: 16),
      ),
    );
  }
}
