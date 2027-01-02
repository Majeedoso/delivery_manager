import 'package:equatable/equatable.dart';

/// A message between Hanya and a person (the owner's ask, 2027-01-01), the
/// same in the six apps.
class Message extends Equatable {
  final int id;
  final String body;

  /// Written on this side: by the person in their app, by any manager in the
  /// Manager app.
  final bool mine;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.body,
    required this.mine,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, body, mine, createdAt];
}

/// Ten messages of a conversation, the newest first.
class MessagesPage extends Equatable {
  final List<Message> messages;

  /// Whether older ones exist.
  final bool hasMore;

  const MessagesPage({required this.messages, required this.hasMore});

  @override
  List<Object?> get props => [messages, hasMore];
}
