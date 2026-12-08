import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'config/appwrite_config.dart';

void main() => runApp(const EcoAgentApp());

class EcoAgentApp extends StatelessWidget {
  const EcoAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Éco-Responsable Agent HYSACAM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF114B36),
          secondary: const Color(0xFFE2B04A),
          surface: const Color(0xFFFAF9F5),
        ),
        useMaterial3: true,
      ),
      home: const AgentHomeScreen(),
    );
  }
}

class AgentHomeScreen extends StatefulWidget {
  const AgentHomeScreen({super.key});
  @override
  State<AgentHomeScreen> createState() => _AgentHomeScreenState();
}

class _AgentHomeScreenState extends State<AgentHomeScreen> {
  int _tab = 0;

  Future<void> _openCoMaps(double lat, double lng, String label) async {
    final cmUri = Uri.parse('cm://route?dll=$lat,$lng&dname=${Uri.encodeComponent(label)}&type=vehicle');
    final geoUri = Uri.parse('geo:$lat,$lng?q=$lat,$lng(${Uri.encodeComponent(label)})');
    if (await canLaunchUrl(cmUri)) {
      await launchUrl(cmUri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF114B36),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tournée HYSACAM — Branche T-016 Sud', style: TextStyle(color: Color(0xFFE2B04A), fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 6),
                  Text('Benne HYS-312 · Appwrite : ${AppwriteConfig.projectId}', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  SizedBox(height: 4),
                  Text('Ngoa-Ekellé → Melen → Biyem-Assi → Mvan → Hub Valorisation', style: TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _stopTile('Carrefour Melen (Critique 95%)', 3.8632, 11.4978),
          _stopTile('Marché Mokolo (88%)', 3.8739, 11.4981),
          _stopTile('Hub Valorisation HYSACAM (Modèle Camtel)', 3.8542, 11.5205),
        ],
      ),
      ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: 60,
        itemBuilder: (_, i) => ListTile(
          leading: CircleAvatar(backgroundColor: const Color(0xFF114B36), child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 12))),
          title: Text('Agent · Écran ${(i + 1).toString().padLeft(2, '0')}'),
          subtitle: const Text('Module opérationnel HYSACAM synchronisé Appwrite'),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF114B36),
        foregroundColor: Colors.white,
        title: const Text('Éco-Agent HYSACAM'),
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.local_shipping), label: 'Tournée & CoMaps'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: '60 Écrans'),
        ],
      ),
    );
  }

  Widget _stopTile(String title, double lat, double lng) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.location_on, color: Color(0xFF114B36)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('GPS: $lat, $lng · Guidage CoMaps hors-ligne'),
        trailing: FilledButton.icon(
          onPressed: () => _openCoMaps(lat, lng, title),
          icon: const Icon(Icons.navigation, size: 16),
          label: const Text('CoMaps'),
        ),
      ),
    );
  }
}
