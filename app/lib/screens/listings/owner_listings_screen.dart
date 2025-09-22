import 'package:flutter/material.dart';
import '../../data/json_storage.dart';
import 'create_owner_listing_screen.dart';
import 'escrow_screen.dart';

class OwnerListingsScreen extends StatefulWidget {
  const OwnerListingsScreen({super.key});

  @override
  State<OwnerListingsScreen> createState() => _OwnerListingsScreenState();
}

class _OwnerListingsScreenState extends State<OwnerListingsScreen> {
  Future<List<dynamic>>? _future;

  @override
  void initState() {
    super.initState();
    _future = JsonStorage.readList('assets/data/listings_owner.json', 'listings_owner.json');
  }

  Future<void> _createListing(BuildContext context) async {
    final TextEditingController title = TextEditingController();
    final TextEditingController desc = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Yeni İlan'),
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
                final list = await JsonStorage.readList('assets/data/listings_owner.json', 'listings_owner.json');
                list.add({
                  'id': 'lo_${DateTime.now().millisecondsSinceEpoch}',
                  'ownerName': 'Sahip',
                  'title': title.text,
                  'description': desc.text,
                  'photos': [],
                });
                await JsonStorage.writeList('listings_owner.json', list);
                if (!context.mounted) return;
                Navigator.pop(context);
                setState(() {
                  _future = JsonStorage.readList('assets/data/listings_owner.json', 'listings_owner.json');
                });
              },
              child: const Text('Oluştur'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Sahip İlanları')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateOwnerListingScreen()),
          );
          if (created == true) {
            setState(() {
              _future = JsonStorage.readList('assets/data/listings_owner.json', 'listings_owner.json');
            });
          }
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data!;
          if (list.isEmpty) return const Center(child: Text('İlan yok'));
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final l = list[i] as Map<String, dynamic>;
              return ListTile(
                leading: Icon(Icons.pets, color: primaryRed),
                title: Text(l['title'] ?? ''),
                subtitle: Text(l['description'] ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.payments_outlined),
                    SizedBox(width: 8),
                    Icon(Icons.chevron_right),
                  ],
                ),
                onTap: () async {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _OwnerListingDetail(listing: l),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _OwnerListingDetail extends StatelessWidget {
  final Map<String, dynamic> listing;
  const _OwnerListingDetail({required this.listing});

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: Text(listing['title'] ?? '')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(listing['description'] ?? ''),
            const SizedBox(height: 12),
            if (listing['price'] != null)
              Text('Fiyat: ₺${listing['price']}', style: Theme.of(context).textTheme.titleMedium),
            if (listing['dateStart'] != null)
              Text('Tarih: ${(listing['dateStart'] as String).split('T').first} - ${(listing['dateEnd'] as String).split('T').first}'),
            const SizedBox(height: 12),
            Text('Teklifler', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            FutureBuilder<List<dynamic>>(
              future: JsonStorage.readList('assets/data/bids.json', 'bids.json'),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                final bids = snapshot.data!
                    .where((b) => (b as Map<String, dynamic>)['listingId'] == listing['id'])
                    .toList();
                if (bids.isEmpty) return const Text('Henüz teklif yok');
                return Column(
                  children: bids.map((b) {
                    final m = b as Map<String, dynamic>;
                    return ListTile(
                      leading: Icon(Icons.person, color: primaryRed),
                      title: Text(m['sitterName'] ?? ''),
                      subtitle: Text(m['offer'] ?? ''),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.lock_outline),
              label: const Text('Güvenli Ödeme'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EscrowScreen(listing: listing),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
