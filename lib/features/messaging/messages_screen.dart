import 'package:flutter/material.dart';
import 'conversation_screen.dart';
import 'messaging_repository.dart';
import 'models.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => MessagesScreenState();
}

class MessagesScreenState extends State<MessagesScreen> {
  List<MessageThread> _threads = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final threads = await MessagingRepository.instance.threads();
      if (!mounted) return;
      setState(() {
        _threads = threads;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_threads.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(children: const [SizedBox(height: 120), Center(child: Text('No conversations yet.'))]),
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.separated(
        itemCount: _threads.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final t = _threads[index];
          return ListTile(
            title: Text(t.otherParty, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${t.jobTitle} — ${t.lastMessage ?? 'No messages yet'}', maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: t.unread > 0
                ? CircleAvatar(radius: 12, child: Text('${t.unread}', style: const TextStyle(fontSize: 12)))
                : null,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ConversationScreen(recipientId: t.recipientId, title: t.otherParty)),
              );
              refresh();
            },
          );
        },
      ),
    );
  }
}
