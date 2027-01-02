import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:equatable/equatable.dart';

/// Someone the manager writes to: their account's id, their name (a place's
/// own) and the app they use.
typedef Person = ({int id, String name, ManagedApp app});

/// A message to everyone of one or several apps.
typedef MessageToEveryone = ({Set<ManagedApp> apps, String text});

/// A line of the manager's messages (the owner's ask, 2027-01-01): the last
/// one of a person's conversation, or one sent to everyone of [app].
class Conversation extends Equatable {
  /// Null for a message to everyone.
  final Person? person;
  final ManagedApp app;
  final String body;

  /// Written by a manager.
  final bool mine;
  final DateTime createdAt;

  /// What the person wrote that no manager has opened.
  final int unread;

  const Conversation({
    this.person,
    required this.app,
    required this.body,
    required this.mine,
    required this.createdAt,
    this.unread = 0,
  });

  @override
  List<Object?> get props => [person, app, body, mine, createdAt, unread];
}

/// Ten lines, the newest first.
class ConversationsPage extends Equatable {
  final List<Conversation> conversations;

  /// What people wrote that no manager has opened, on every page: the number
  /// on the home.
  final int unread;
  final bool hasMore;

  const ConversationsPage({
    required this.conversations,
    required this.unread,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [conversations, unread, hasMore];
}
