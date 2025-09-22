import 'package:flutter/foundation.dart';
import '../models/sitter.dart';
import '../models/chat.dart';
import 'json_storage.dart';

class MockRepository {
  static List<SitterProfile> sitters = [];

  static List<ChatThread> threads = [];

  static Future<List<SitterProfile>> fetchSitters({String? city}) async {
    if (sitters.isEmpty) {
      final list = await JsonStorage.readList('assets/data/sitters.json', 'sitters.json');
      sitters = list
          .map((e) => SitterProfile(
                id: e['id'],
                name: e['name'],
                city: e['city'],
                rating: (e['rating'] as num).toDouble(),
                bio: e['bio'],
              ))
          .toList();
    }
    await Future.delayed(const Duration(milliseconds: 150));
    if (city == null || city.isEmpty) return sitters;
    return sitters.where((s) => s.city == city).toList(growable: false);
  }

  static Future<List<ChatThread>> fetchThreads() async {
    if (threads.isEmpty) {
      final list = await JsonStorage.readList('assets/data/threads.json', 'threads.json');
      threads = list
          .map((t) => ChatThread(
                id: t['id'],
                userAName: t['userAName'],
                userBName: t['userBName'],
                messages: (t['messages'] as List<dynamic>)
                    .map((m) => ChatMessage(
                          id: m['id'],
                          senderName: m['senderName'],
                          content: m['content'],
                          sentAt: DateTime.parse(m['sentAt']),
                        ))
                    .toList(),
              ))
          .toList();
    }
    await Future.delayed(const Duration(milliseconds: 120));
    return threads;
  }

  static Future<void> sendMessage(String threadId, ChatMessage message) async {
    await Future.delayed(const Duration(milliseconds: 120));
    final thread = threads.firstWhere((t) => t.id == threadId);
    thread.messages.add(message);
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
    if (kDebugMode) {
      // ignore: avoid_print
      print('Message sent to $threadId: ${message.content}');
    }
  }
}


