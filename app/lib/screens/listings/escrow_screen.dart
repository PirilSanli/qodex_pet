import 'package:flutter/material.dart';
import '../../data/json_storage.dart';

class EscrowScreen extends StatefulWidget {
  final Map<String, dynamic> listing;
  const EscrowScreen({super.key, required this.listing});

  @override
  State<EscrowScreen> createState() => _EscrowScreenState();
}

class _EscrowScreenState extends State<EscrowScreen> {
  bool _ownerConfirmed = false;
  bool _sitterConfirmed = false;
  bool _processing = false;

  Future<void> _releaseFunds() async {
    setState(() => _processing = true);
    final escrow = await JsonStorage.readList('assets/data/escrow.json', 'escrow.json').catchError((_) => <dynamic>[]);
    escrow.add({
      'id': 'es_${DateTime.now().millisecondsSinceEpoch}',
      'listingId': widget.listing['id'],
      'amount': widget.listing['price'] ?? 0,
      'releasedAt': DateTime.now().toIso8601String(),
    });
    await JsonStorage.writeList('escrow.json', escrow);
    if (!mounted) return;
    setState(() => _processing = false);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final price = widget.listing['price'] ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Güvenli Ödeme')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: (_ownerConfirmed && _sitterConfirmed && !_processing) ? _releaseFunds : null,
              child: _processing ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Ödemeyi Serbest Bırak'),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tutar: ₺$price', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            const Text('Ödeme, sahip ve bakıcının birlikte onayı ile serbest bırakılır.'),
            const Divider(height: 32),
            CheckboxListTile(
              title: const Text('Sahip: İade alındı onayı'),
              value: _ownerConfirmed,
              onChanged: (v) => setState(() => _ownerConfirmed = v ?? false),
            ),
            CheckboxListTile(
              title: const Text('Bakıcı: İade edildi onayı'),
              value: _sitterConfirmed,
              onChanged: (v) => setState(() => _sitterConfirmed = v ?? false),
            ),
          ],
        ),
      ),
    );
  }
}


