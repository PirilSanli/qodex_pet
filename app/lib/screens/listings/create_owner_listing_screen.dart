import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/json_storage.dart';

class CreateOwnerListingScreen extends StatefulWidget {
  const CreateOwnerListingScreen({super.key});

  @override
  State<CreateOwnerListingScreen> createState() => _CreateOwnerListingScreenState();
}

class _CreateOwnerListingScreenState extends State<CreateOwnerListingScreen> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  final TextEditingController _price = TextEditingController();
  DateTimeRange? _dateRange;
  final List<XFile> _photos = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final images = await _picker.pickMultiImage(imageQuality: 80);
    if (images.isNotEmpty) {
      setState(() => _photos.addAll(images));
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final res = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (res != null) setState(() => _dateRange = res);
  }

  Future<void> _submit() async {
    if (_title.text.isEmpty || _dateRange == null || _price.text.isEmpty) return;
    final list = await JsonStorage.readList('assets/data/listings_owner.json', 'listings_owner.json');
    list.add({
      'id': 'lo_${DateTime.now().millisecondsSinceEpoch}',
      'ownerName': 'Sahip',
      'title': _title.text,
      'description': _desc.text,
      'price': double.tryParse(_price.text) ?? 0,
      'dateStart': _dateRange!.start.toIso8601String(),
      'dateEnd': _dateRange!.end.toIso8601String(),
      'photos': _photos.map((e) => e.path).toList(),
    });
    await JsonStorage.writeList('listings_owner.json', list);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni İlan (Sahip)')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text('Yayınla'),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Başlık')),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            decoration: const InputDecoration(labelText: 'Açıklama'),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Fiyat (₺)'),
          ),
          const SizedBox(height: 12),
          ListTile(
            title: const Text('Tarih Aralığı'),
            subtitle: Text(_dateRange == null
                ? 'Seçilmedi'
                : '${_dateRange!.start.toString().split(' ').first} - ${_dateRange!.end.toString().split(' ').first}'),
            trailing: const Icon(Icons.date_range),
            onTap: _pickDateRange,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._photos.map((p) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(File(p.path), width: 90, height: 90, fit: BoxFit.cover),
                  )),
              InkWell(
                onTap: _pickPhotos,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.add_a_photo_outlined),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


