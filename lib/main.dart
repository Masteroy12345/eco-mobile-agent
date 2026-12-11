import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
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
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF114B36),
          secondary: const Color(0xFFDDA63A),
          surface: const Color(0xFFF7F8F4),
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
  String _etaBanner = '';

  Future<void> _openCoMaps(double lat, double lng, String label) async {
    final cmUri = Uri.parse('cm://route?dll=$lat,$lng&dname=${Uri.encodeComponent(label)}&type=vehicle');
    final geoUri = Uri.parse('geo:$lat,$lng?q=$lat,$lng(${Uri.encodeComponent(label)})');
    if (await canLaunchUrl(cmUri)) {
      await launchUrl(cmUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _fetchEtaAndNavigate(double lat, double lng, String label) async {
    try {
      final res = await http
          .get(Uri.parse('${EcoMapsConfig.baseUrl}/api/distance?from=11.5205,3.8542&to=$lng,$lat&country=cameroon'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        setState(() => _etaBanner = '$label · ${d['distanceKm']} km · ${d['durationMin']} min (route réelle)');
      }
    } catch (_) {}
    await _openCoMaps(lat, lng, label);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _tab == 0 ? _buildTourneeFigma() : _buildOtherTab(),
      ),
      bottomNavigationBar: _buildFigmaBottomBar(),
    );
  }

  // Pixel-perfect match to Figma 9:82 (Mobile agent · 04 Ma tournée)
  Widget _buildTourneeFigma() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      children: [
        // Top Header: Ma tournée + circular map pin button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Ma tournée', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF142820))),
            GestureDetector(
              onTap: () => launchUrl(Uri.parse(EcoMapsConfig.map3dUrl), mode: LaunchMode.externalApplication),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE5EBE7)),
                ),
                child: const Icon(Icons.location_on_outlined, color: Color(0xFF142820), size: 22),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Progress Card: T-012 · 2 / 5 points · 40 %
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5EBE7)),
          ),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('T-012 · 2 / 5 points', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF142820))),
                  Text('40 %', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF142820))),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: const LinearProgressIndicator(
                  value: 0.40,
                  minHeight: 7,
                  backgroundColor: Color(0xFFE6EEE9),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF16794F)),
                ),
              ),
            ],
          ),
        ),
        if (_etaBanner.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFFE6F4EC), borderRadius: BorderRadius.circular(10)),
            child: Text(_etaBanner, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF114B36))),
          ),
        ],
        const SizedBox(height: 12),

        // Done Stop 1
        _doneStop('Entrée campus', '07:10 · 14 kg'),
        const SizedBox(height: 10),

        // Done Stop 2
        _doneStop('Carrefour Melen', '07:42 · 22 kg'),
        const SizedBox(height: 10),

        // Active Stop 3 (Exact Dark Forest Green Card #0E3526 + Gold Circle 3 + Gold Arrow)
        GestureDetector(
          onTap: () => _fetchEtaAndNavigate(3.8632, 11.4978, 'Marché de Melen'),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0E3526),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: Color(0xFFDDA63A),
                  child: Text('3', style: TextStyle(color: Color(0xFF142820), fontWeight: FontWeight.w800, fontSize: 15)),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Marché de Melen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15.5)),
                      SizedBox(height: 3),
                      Text('En cours · 08:20 · Tap pour CoMaps', style: TextStyle(color: Color(0xFFB7D2C5), fontSize: 12.5)),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward, color: Color(0xFFDDA63A), size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Upcoming Stop 4 & 5
        _pendingStop('4', 'Rue de la Poste', '09:05', 3.8667, 11.5167),
        const SizedBox(height: 10),
        _pendingStop('5', 'Dépôt Nkolfoulou', '09:50', 3.8542, 11.5205),
        const SizedBox(height: 14),

        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(backgroundColor: Color(0xFF114B36), content: Text('Incident terrain transmis au Back-Office HYSACAM.')),
              );
            },
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFE6EFE9),
              foregroundColor: const Color(0xFF142820),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Signaler un incident', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _doneStop(String title, String sub) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EBE7)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 19,
            backgroundColor: Color(0xFF16794F),
            child: Icon(Icons.check, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF142820))),
                const SizedBox(height: 2),
                Text(sub, style: const TextStyle(fontSize: 12.5, color: Color(0xFF63756C))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: const Color(0xFFE6F4EC), borderRadius: BorderRadius.circular(99)),
            child: const Text('Fait', style: TextStyle(color: Color(0xFF157347), fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _pendingStop(String num, String title, String time, double lat, double lng) {
    return GestureDetector(
      onTap: () => _fetchEtaAndNavigate(lat, lng, title),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5EBE7)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: const Color(0xFFE9F0EC),
              child: Text(num, style: const TextStyle(color: Color(0xFF5D6F66), fontWeight: FontWeight.w800, fontSize: 14)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF142820))),
                  const SizedBox(height: 2),
                  Text(time, style: const TextStyle(fontSize: 12.5, color: Color(0xFF63756C))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherTab() {
    final titles = ['Ma tournée', 'Scanner QR / Pesée Hub', 'Historique des tournées', 'Profil Agent HYSACAM'];
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(titles[_tab], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => launchUrl(Uri.parse(EcoMapsConfig.map3dUrl), mode: LaunchMode.externalApplication),
          icon: const Icon(Icons.map),
          label: const Text('Ouvrir Carte 3D Live (VPS)'),
        ),
      ],
    );
  }

  // Exact 4-tab Bottom Bar from Figma 9:82 (Tournée, Scanner, Historique, Profil)
  Widget _buildFigmaBottomBar() {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5EBE7))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navBtn(0, Icons.local_shipping_outlined, 'Tournée'),
          _navBtn(1, Icons.qr_code_scanner, 'Scanner'),
          _navBtn(2, Icons.access_time, 'Historique'),
          _navBtn(3, Icons.person_outline, 'Profil'),
        ],
      ),
    );
  }

  Widget _navBtn(int idx, IconData icon, String label) {
    final active = _tab == idx;
    final col = active ? const Color(0xFF16794F) : const Color(0xFF63756C);
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: col, size: 23),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w800 : FontWeight.w500, color: col)),
        ],
      ),
    );
  }
}
