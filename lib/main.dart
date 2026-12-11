import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'config/appwrite_config.dart';
import 'config/maps_config.dart';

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
  String _etaInfo = 'Calculer l\'itinéraire réel via Kernel Forge Maps VPS';
  final TextEditingController _kgCtrl = TextEditingController(text: '25');
  String _material = 'PET';
  String _weighResult = '';

  Future<void> _openCoMaps(double lat, double lng, String label) async {
    final cmUri = Uri.parse('cm://route?dll=$lat,$lng&dname=${Uri.encodeComponent(label)}&type=vehicle');
    final geoUri = Uri.parse('geo:$lat,$lng?q=$lat,$lng(${Uri.encodeComponent(label)})');
    if (await canLaunchUrl(cmUri)) {
      await launchUrl(cmUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _checkRealEta(double lng, double lat, String name) async {
    setState(() => _etaInfo = 'Calcul route réelle vers $name...');
    try {
      final uri = Uri.parse(
        '${EcoMapsConfig.baseUrl}/api/distance?from=11.5205,3.8542&to=$lng,$lat&country=cameroon',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        setState(() {
          _etaInfo = '$name : ${d['distanceKm']} km · ${d['durationMin']} min (route réelle)';
        });
      }
    } catch (e) {
      setState(() => _etaInfo = 'Erreur API Maps VPS : $e');
    }
  }

  void _computeWeigh() {
    final kg = double.tryParse(_kgCtrl.text.trim()) ?? 0;
    final prices = {'PET': 250, 'ALUMINIUM': 650, 'CARTON': 120};
    final co2 = {'PET': 1.8, 'ALUMINIUM': 9.2, 'CARTON': 0.9};
    final fcfa = (kg * (prices[_material] ?? 200)).round();
    final co2Kg = (kg * (co2[_material] ?? 1.0)).toStringAsFixed(1);
    setState(() {
      _weighResult = 'Lot validé : $kg kg $_material → $fcfa FCFA crédités · $co2Kg kg CO₂ évité (MRV)';
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      // Tab 0: Tournée & CoMaps
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF114B36),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tournée HYSACAM — Branche T-016 Sud',
                      style: TextStyle(color: Color(0xFFE2B04A), fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  const Text('Benne HYS-312 · Appwrite : ${AppwriteConfig.projectId}',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(_etaInfo, style: const TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => launchUrl(Uri.parse(EcoMapsConfig.map3dUrl), mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.map),
            label: const Text('Ouvrir Carte 3D Live (2 Bennes en boucle)'),
          ),
          const SizedBox(height: 10),
          _stopTile('Carrefour Melen (Critique 95%)', 3.8632, 11.4978),
          _stopTile('Marché Mokolo (88%)', 3.8739, 11.4981),
          _stopTile('Bastos (T-012 Nord)', 3.8920, 11.5112),
          _stopTile('Hub Valorisation HYSACAM (Modèle Camtel)', 3.8542, 11.5205),
        ],
      ),
      // Tab 1: Pesée Hub Valorisation & MRV
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Pesée & Validation Lot au Hub Valorisation',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _material,
            decoration: const InputDecoration(labelText: 'Matière triée', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'PET', child: Text('Plastique PET (250 FCFA/kg)')),
              DropdownMenuItem(value: 'ALUMINIUM', child: Text('Aluminium Canettes (650 FCFA/kg)')),
              DropdownMenuItem(value: 'CARTON', child: Text('Carton propre (120 FCFA/kg)')),
            ],
            onChanged: (v) => setState(() => _material = v ?? 'PET'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _kgCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Poids pesé (kg)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _computeWeigh,
            icon: const Icon(Icons.scale),
            label: const Text('Valider la pesée & créditer le citoyen'),
          ),
          if (_weighResult.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(color: const Color(0xFFE8F3EE), child: Padding(padding: const EdgeInsets.all(14), child: Text(_weighResult))),
          ],
        ],
      ),
      // Tab 2: 60 Écrans
      ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: 60,
        itemBuilder: (_, i) => ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF114B36),
            child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          title: Text('Agent · Écran ${(i + 1).toString().padLeft(2, '0')}'),
          subtitle: const Text('Module opérationnel HYSACAM (Appwrite + Maps VPS + CoMaps)'),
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
          NavigationDestination(icon: Icon(Icons.local_shipping), label: 'Tournée'),
          NavigationDestination(icon: Icon(Icons.scale), label: 'Pesée Hub'),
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
        subtitle: Text('GPS: $lat, $lng · Tap pour ETA réel'),
        onTap: () => _checkRealEta(lng, lat, title),
        trailing: FilledButton.icon(
          onPressed: () => _openCoMaps(lat, lng, title),
          icon: const Icon(Icons.navigation, size: 16),
          label: const Text('CoMaps'),
        ),
      ),
    );
  }
}
