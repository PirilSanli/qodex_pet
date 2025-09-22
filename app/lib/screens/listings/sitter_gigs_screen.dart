import 'package:flutter/material.dart';
import '../../data/json_storage.dart';
import 'create_sitter_gig_screen.dart';

class SitterGigsScreen extends StatefulWidget {
  const SitterGigsScreen({super.key});

  @override
  State<SitterGigsScreen> createState() => _SitterGigsScreenState();
}

class _SitterGigsScreenState extends State<SitterGigsScreen> {
  Future<List<dynamic>>? _future;

  @override
  void initState() {
    super.initState();
    _future = JsonStorage.readList('assets/data/gigs_sitter.json', 'gigs_sitter.json');
  }

  Future<void> _createGig(BuildContext context) async {
    final TextEditingController title = TextEditingController();
    final TextEditingController desc = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Yeni Hizmet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'Başlık')),
            const SizedBox(height: 8),
            TextField(controller: desc, decoration: const InputDecoration(labelText: 'Açıklama')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              final list = await JsonStorage.readList('assets/data/gigs_sitter.json', 'gigs_sitter.json');
              list.add({
                'id': 'gs_${DateTime.now().millisecondsSinceEpoch}',
                'sitterName': 'Bakıcı',
                'title': title.text,
                'description': desc.text,
              });
              await JsonStorage.writeList('gigs_sitter.json', list);
              if (!context.mounted) return;
              Navigator.pop(context);
              setState(() {
                _future = JsonStorage.readList('assets/data/gigs_sitter.json', 'gigs_sitter.json');
              });
            },
            child: const Text('Oluştur'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Bakıcı Hizmetleri')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateSitterGigScreen()),
          );
          if (created == true) {
            setState(() {
              _future = JsonStorage.readList('assets/data/gigs_sitter.json', 'gigs_sitter.json');
            });
          }
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final list = snapshot.data!;
          if (list.isEmpty) return const Center(child: Text('Hizmet yok'));
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final g = list[i] as Map<String, dynamic>;
              return ListTile(
                leading: Icon(Icons.pets, color: primaryRed),
                title: Text(g['title'] ?? ''),
                subtitle: Text(g['description'] ?? ''),
              );
            },
          );
        },
      ),
    );
  }
}


