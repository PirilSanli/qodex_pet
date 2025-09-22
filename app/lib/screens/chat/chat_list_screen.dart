import 'package:flutter/material.dart';
import '../../data/mock_repository.dart';
import '../../models/chat.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ChatThread>>(
      future: MockRepository.fetchThreads(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final threads = snapshot.data!;
        if (threads.isEmpty) return const Center(child: Text('Mesaj yok'));
        return ListView.separated(
          itemCount: threads.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final t = threads[i];
            final other = t.userBName;
            return ListTile(
              leading: CircleAvatar(
                child: Text(other.substring(0, 1)),
              ),
              title: Text(other),
              subtitle: t.messages.isNotEmpty
                  ? Text(t.messages.last.content, maxLines: 1, overflow: TextOverflow.ellipsis)
                  : const Text('Yeni sohbet'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(thread: t),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}


