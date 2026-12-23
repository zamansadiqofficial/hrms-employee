import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../../profile/provider/profile_provider.dart';
import '../provider/chat_provider.dart';

/// Message thread — now driven by a real Supabase Realtime subscription
/// instead of polling. New messages arrive over a websocket the instant
/// they're inserted (RLS-checked via the parallel Supabase Auth session,
/// see the realtime_messages_participant policy).
class ChatThreadScreen extends ConsumerStatefulWidget {
  const ChatThreadScreen({
    super.key,
    required this.conversationId,
    required this.title,
  });
  final String conversationId;
  final String title;

  @override
  ConsumerState<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends ConsumerState<ChatThreadScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  sb.RealtimeChannel? _channel;

  @override
  void initState() {
    super.initState();
    if (ref.read(profileProvider).profile == null) {
      ref.read(profileProvider.notifier).fetchProfile();
    }
    _subscribeToNewMessages();
  }

  @override
  void dispose() {
    if (_channel != null) sb.Supabase.instance.client.removeChannel(_channel!);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Subscribes to INSERTs on `messages` for this conversation only.
  /// The row-level filter here is a client-side convenience (matches the
  /// query); the REAL security boundary is the Postgres RLS policy, which
  /// runs regardless of what filter this subscription specifies.
  void _subscribeToNewMessages() {
    final client = sb.Supabase.instance.client;
    _channel = client
        .channel('messages:${widget.conversationId}')
        .onPostgresChanges(
          event: sb.PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: sb.PostgresChangeFilter(
            type: sb.PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: widget.conversationId,
          ),
          callback: (payload) {
            // The realtime payload has raw DB column names, not the joined
            // sender_name our REST endpoint returns — refetch that one
            // message's context cheaply by just re-pulling the full thread.
            // For a small per-conversation message count this is simpler
            // and more correct than trying to reconstruct sender_name
            // client-side from a payload that doesn't include it.
            ref.invalidate(chatMessagesProvider(widget.conversationId));
          },
        )
        .subscribe();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    // Still sent through our own backend (not direct Supabase insert) so
    // the notify()-to-other-participants side effect keeps firing. The
    // Realtime subscription above is what makes it show up instantly for
    // everyone, including the sender's other open sessions.
    await ref
        .read(chatProvider.notifier)
        .sendMessage(widget.conversationId, text);
  }

  @override
  Widget build(BuildContext context) {
    final myEmployeeId = ref.watch(profileProvider).profile?.id;
    final messages = ref.watch(chatMessagesProvider(widget.conversationId));
    ref.listen(chatMessagesProvider(widget.conversationId), (previous, next) {
      if (next.hasValue) _scrollToBottom();
    });

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: messages.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load messages.'),
                    TextButton(
                      onPressed: () => ref.invalidate(
                        chatMessagesProvider(widget.conversationId),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (items) => ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final message = items[index];
                  final isMine = message.senderId == myEmployeeId;
                  return Align(
                    alignment: isMine
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      decoration: BoxDecoration(
                        color: isMine
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isMine)
                            Text(
                              message.senderName,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          Text(message.body),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(hintText: 'Message...'),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send), onPressed: _send),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
