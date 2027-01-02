import 'package:delivery_manager/features/messages/domain/entities/message.dart';

/// A message as the server writes it, the same in the six apps
/// (Message::shownTo): at the hour of this phone.
Message messageFromJson(Map<String, dynamic> json) => Message(
  id: json['id'] as int,
  body: json['body'] as String,
  mine: json['mine'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
);

MessagesPage messagesPageFromJson(Map<String, dynamic> json) => MessagesPage(
  messages: [
    for (final message in json['messages'] as List)
      messageFromJson(message as Map<String, dynamic>),
  ],
  hasMore: (json['pagination'] as Map)['has_more_pages'] as bool,
);
