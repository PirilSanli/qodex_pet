import 'package:flutter/material.dart';
import '../../data/mock_repository.dart';
import '../../data/json_storage.dart';
import '../../models/sitter.dart';
import '../chat/chat_screen.dart';
import '../../models/chat.dart';
import '../reviews/reviews_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _cityController = TextEditingController();
  Future<List<SitterProfile>>? _future;

  @override
  void initState() {
    super.initState();
    _future = MockRepository.fetchSitters();
  }

  void _search() {
    setState(() {
      _future = MockRepository.fetchSitters(city: _cityController.text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    hintText: 'Şehir ile ara (örn. İstanbul)',
                  ),
                  onSubmitted: (_) => _search(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _search,
                icon: Icon(Icons.search, color: primaryRed),
              )
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<SitterProfile>>(
            future: _future,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final sitters = snapshot.data!;
              if (sitters.isEmpty) {
                return const Center(child: Text('Sonuç bulunamadı'));
              }
              return ListView.separated(
                itemCount: sitters.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final s = sitters[i];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: primaryRed.withOpacity(0.08),
                      child: Icon(Icons.person, color: primaryRed),
                    ),
                    title: Text(s.name),
                    subtitle: Text('${s.city} • ${s.rating.toStringAsFixed(1)} ⭐️'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => _SitterDetail(profile: s),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SitterDetail extends StatelessWidget {
  final SitterProfile profile;
  const _SitterDetail({required this.profile});

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: Text(profile.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: primaryRed.withOpacity(0.08),
                  child: Icon(Icons.person, color: primaryRed),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: Theme.of(context).textTheme.titleLarge),
                    Text('${profile.city} • ${profile.rating.toStringAsFixed(1)} ⭐️'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(profile.bio),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.pets, color: primaryRed),
                const SizedBox(width: 6),
                Text('Pati Onaylı', style: TextStyle(color: primaryRed, fontWeight: FontWeight.w600)),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final threadId = 't_${profile.id}';
                  // Ensure thread exists or create
                  final threads = await MockRepository.fetchThreads();
                  final exists = threads.any((t) => t.id == threadId);
                  if (!exists) {
                    threads.add(ChatThread(id: threadId, userAName: 'Sahip', userBName: profile.name, messages: []));
                    await JsonStorage.writeList('threads.json', threads
                        .map((t) => {
                              'id': t.id,
                              'userAName': t.userAName,
                              'userBName': t.userBName,
                              'messages': t.messages
                                  .map((m) => {
                                        'id': m.id,
                                        'senderName': m.senderName,
                                        'content': m.content,
                                        'sentAt': m.sentAt.toIso8601String(),
                                      })
                                  .toList(),
                            })
                        .toList());
                  }
                  if (!context.mounted) return;
                  final thread = threads.firstWhere((t) => t.id == threadId);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(thread: thread),
                    ),
                  );
                },
                child: const Text('Mesaj Gönder'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReviewsScreen(sitterId: profile.id),
                    ),
                  );
                },
                child: const Text('Yorumları Gör / Yaz'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


