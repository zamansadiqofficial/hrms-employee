import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class ConversationItem {
  final String id;
  final bool isGroup;
  final String? title;
  final String? lastMessage;
  final String? lastMessageAt;
  final int unreadCount;
  final List<String> otherParticipantNames;

  ConversationItem({
    required this.id,
    required this.isGroup,
    this.title,
    this.lastMessage,
    this.lastMessageAt,
    required this.unreadCount,
    required this.otherParticipantNames,
  });

  String get displayTitle {
    if (title != null && title!.isNotEmpty) return title!;
    if (otherParticipantNames.isNotEmpty) {
      return otherParticipantNames.join(', ');
    }
    return 'Conversation';
  }

  factory ConversationItem.fromJson(Map<String, dynamic> json) =>
      ConversationItem(
        id: json['id'] as String,
        isGroup: json['is_group'] as bool? ?? false,
        title: json['title'] as String?,
        lastMessage: json['last_message'] as String?,
        lastMessageAt: json['last_message_at'] as String?,
        unreadCount: json['unread_count'] as int? ?? 0,
        otherParticipantNames:
            (json['other_participant_names'] as List?)
                ?.whereType<String>()
                .toList() ??
            [],
      );
}

class ChatMessage {
  final String id;
  final String body;
  final String senderId;
  final String senderName;
  final String createdAt;

  ChatMessage({
    required this.id,
    required this.body,
    required this.senderId,
    required this.senderName,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as String,
    body: json['body'] as String,
    senderId: json['sender_id'] as String,
    senderName: json['sender_name'] as String? ?? '—',
    createdAt: json['created_at'] as String,
  );
}

class ChatState {
  final bool isLoadingConversations;
  final String? errorMessage;
  final List<ConversationItem> conversations;

  const ChatState({
    this.isLoadingConversations = false,
    this.errorMessage,
    this.conversations = const [],
  });

  int get unreadCount => conversations.where((n) => n.unreadCount > 0).length;

  ChatState copyWith({
    bool? isLoadingConversations,
    String? errorMessage,
    List<ConversationItem>? conversations,
  }) {
    return ChatState(
      isLoadingConversations:
          isLoadingConversations ?? this.isLoadingConversations,
      errorMessage: errorMessage,
      conversations: conversations ?? this.conversations,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier(this._ref) : super(const ChatState());
  final Ref _ref;

  Future<void> fetchConversations() async {
    state = state.copyWith(isLoadingConversations: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/chat/conversations');
      final list = (response.data['conversations'] as List)
          .map((j) => ConversationItem.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(
        isLoadingConversations: false,
        conversations: list,
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoadingConversations: false,
        errorMessage: _extractError(e),
      );
    }
  }

  /// Returns the conversation id, starting a new one or reusing an existing
  /// 1:1 thread with this employee (backend handles dedup).
  Future<String?> startConversation(String otherEmployeeId) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.post(
        '/chat/conversations',
        data: {
          'participantIds': [otherEmployeeId],
        },
      );
      return response.data['conversation']['id'] as String;
    } on DioException {
      return null;
    }
  }

  Future<List<ChatMessage>> fetchMessages(String conversationId) async {
    final dio = _ref.read(apiClientProvider).dio;
    final response = await dio.get(
      '/chat/conversations/$conversationId/messages',
    );
    return (response.data['messages'] as List)
        .map((j) => ChatMessage.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<bool> sendMessage(String conversationId, String body) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post(
        '/chat/conversations/$conversationId/messages',
        data: {'body': body},
      );
      return true;
    } on DioException {
      return false;
    }
  }

  String _extractError(DioException e) {
    if (e.response?.data is Map && e.response?.data['error'] != null) {
      return e.response!.data['error'] as String;
    }
    return 'Could not reach the server';
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});

final chatMessagesProvider = FutureProvider.autoDispose
    .family<List<ChatMessage>, String>(
      (ref, conversationId) =>
          ref.watch(chatProvider.notifier).fetchMessages(conversationId),
    );
