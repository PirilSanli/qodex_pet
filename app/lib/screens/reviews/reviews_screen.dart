import 'package:flutter/material.dart';
import '../../data/json_storage.dart';

class ReviewsScreen extends StatefulWidget {
  final String sitterId;
  const ReviewsScreen({super.key, required this.sitterId});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  Future<List<dynamic>>? _future;
  final TextEditingController _comment = TextEditingController();
  double _rating = 5;

  @override
  void initState() {
    super.initState();
    _future = JsonStorage.readList('assets/data/reviews.json', 'reviews.json');
  }

  Future<void> _submit() async {
    final list = await JsonStorage.readList('assets/data/reviews.json', 'reviews.json');
    list.add({'sitterId': widget.sitterId, 'ownerName': 'Sahip', 'rating': _rating, 'comment': _comment.text});
    await JsonStorage.writeList('reviews.json', list);
    setState(() {
      _future = JsonStorage.readList('assets/data/reviews.json', 'reviews.json');
      _comment.clear();
      _rating = 5;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Değerlendirmeler')),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _future,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final reviews = snapshot.data!
                    .where((r) => (r as Map<String, dynamic>)['sitterId'] == widget.sitterId)
                    .toList();
                if (reviews.isEmpty) return const Center(child: Text('Yorum yok'));
                return ListView.separated(
                  itemCount: reviews.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final m = reviews[i] as Map<String, dynamic>;
                    return ListTile(
                      leading: Icon(Icons.person, color: primaryRed),
                      title: Text('${m['ownerName']} • ${m['rating']} ⭐️'),
                      subtitle: Text(m['comment'] ?? ''),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text('Puan:'),
                    Expanded(
                      child: Slider(
                        value: _rating,
                        min: 1,
                        max: 5,
                        divisions: 8,
                        label: _rating.toStringAsFixed(1),
                        onChanged: (v) => setState(() => _rating = v),
                      ),
                    ),
                  ],
                ),
                TextField(
                  controller: _comment,
                  decoration: const InputDecoration(hintText: 'Yorumunuz'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: _submit, child: const Text('Gönder')),
              ],
            ),
          )
        ],
      ),
    );
  }
}


