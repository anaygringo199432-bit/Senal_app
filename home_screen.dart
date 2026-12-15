import 'package:flutter/material.dart';
import '../main.dart';
import '../models/channel.dart';
import '../services/m3u_parser.dart';
import '../services/storage_service.dart';
import '../widgets/load_list_sheet.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Channel> _channels = [];

  @override
  void initState() {
    super.initState();
    _restoreSavedList();
  }

  Future<void> _restoreSavedList() async {
    final saved = await StorageService.loadSavedList();
    if (saved != null) {
      final parsed = M3UParser.parse(saved);
      if (parsed.isNotEmpty) setState(() => _channels = parsed);
    }
  }

  Future<void> _openLoader() async {
    final text = await showLoadListSheet(context);
    if (text == null) return;
    final parsed = M3UParser.parse(text);
    if (parsed.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se encontraron canales en esta lista.')),
        );
      }
      return;
    }
    setState(() => _channels = parsed);
  }

  void _play(Channel c) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlayerScreen(channel: c)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.text),
            children: [
              TextSpan(text: 'Señ'),
              TextSpan(text: 'al', style: TextStyle(color: AppColors.accent)),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _openLoader,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.text,
              ),
              child: const Text('Cargar lista'),
            ),
          ),
        ],
      ),
      body: _channels.isEmpty ? _emptyState() : _content(),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Pega o carga tu lista M3U y mira tus canales',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
              'Señal no incluye ningún canal propio: carga la lista de tu '
              'proveedor de IPTV legal para empezar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textDim),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _openLoader,
              child: const Text('Cargar mi lista'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content() {
    final Map<String, List<Channel>> groups = {};
    for (final c in _channels) {
      groups.putIfAbsent(c.group, () => []).add(c);
    }
    final first = _channels.first;

    return ListView(
      children: [
        // Banner destacado
        Container(
          height: 240,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF5A2C1D), AppColors.bg2],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(first.group.toUpperCase(),
                  style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(first.name,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _play(first),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Reproducir'),
              ),
            ],
          ),
        ),
        // Carruseles por categoría
        ...groups.entries.map((entry) => _categoryRow(entry.key, entry.value)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _categoryRow(String title, List<Channel> list) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final c = list[i];
                return GestureDetector(
                  onTap: () => _play(c),
                  child: Container(
                    width: 130,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8)),
                            child: c.logo.isNotEmpty
                                ? Image.network(
                                    c.logo,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => _placeholder(c.name),
                                  )
                                : _placeholder(c.name),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            c.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(String name) {
    return Container(
      color: AppColors.bg2,
      alignment: Alignment.center,
      child: Text(
        name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase(),
        style: const TextStyle(color: AppColors.textDim, fontWeight: FontWeight.bold),
      ),
    );
  }
}
