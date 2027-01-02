import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';

/// A page of the manager's messages as the server writes it
/// (ManagerMessagesController::index): no `user_id` for one sent to everyone.
ConversationsPage conversationsPageFromJson(Map<String, dynamic> json) =>
    ConversationsPage(
      conversations: [
        for (final line in json['conversations'] as List)
          _conversationFromJson(line as Map<String, dynamic>),
      ],
      unread: json['unread'] as int,
      hasMore: (json['pagination'] as Map)['has_more_pages'] as bool,
    );

Conversation _conversationFromJson(Map<String, dynamic> json) {
  final app = ManagedApp.values.byName(json['app'] as String);
  final id = json['user_id'] as int?;
  return Conversation(
    person: id == null
        ? null
        : (id: id, name: json['name'] as String, app: app),
    app: app,
    body: json['body'] as String,
    mine: json['mine'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    unread: json['unread'] as int,
  );
}
