// ignore_for_file: unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/chat_provider.dart';
import 'chat_thread_screen.dart';
import 'new_conversation_dialog.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatProvider.notifier).fetchConversations();
    });
  }

  Future<void> _startNewChat() async {
    final employeeId = await showNewConversationDialog(context);
    if (employeeId == null || !mounted) return;

    final conversationId = await ref
        .read(chatProvider.notifier)
        .startConversation(employeeId);
    if (conversationId == null || !mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            ChatThreadScreen(conversationId: conversationId, title: 'Chat'),
      ),
    );
    ref.read(chatProvider.notifier).fetchConversations();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.refresh),
        //     onPressed: () =>
        //         ref.read(chatProvider.notifier).fetchConversations(),
        //   ),
        // ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        onPressed: _startNewChat,
        child: const Icon(Icons.add_comment_outlined),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(chatProvider.notifier).fetchConversations(),
        child: state.conversations.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text(
                      'No conversations yet. Tap + to message someone.',
                    ),
                  ),
                ],
              )
            : ListView.separated(
                itemCount: state.conversations.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final c = state.conversations[index];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        c.isGroup
                            ? Icons.groups_outlined
                            : Icons.person_outline,
                      ),
                    ),
                    title: Text(c.displayTitle),
                    subtitle: c.lastMessage != null
                        ? Text(
                            c.lastMessage!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : const Text('No messages yet'),
                    trailing: c.unreadCount > 0
                        ? CircleAvatar(
                            radius: 10,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            child: Text(
                              '${c.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          )
                        : null,
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ChatThreadScreen(
                            conversationId: c.id,
                            title: c.displayTitle,
                          ),
                        ),
                      );
                      ref.read(chatProvider.notifier).fetchConversations();
                    },
                  );
                },
              ),
      ),
    );
  }
}
