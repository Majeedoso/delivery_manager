import 'package:equatable/equatable.dart';

abstract class ConversationEvent extends Equatable {
  const ConversationEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the newest messages. [quiet]: again while the page is open, which
/// shows neither a wait nor a failure.
class LoadConversationEvent extends ConversationEvent {
  final bool quiet;

  const LoadConversationEvent({this.quiet = false});

  @override
  List<Object?> get props => [quiet];
}

/// Reads the messages before those shown.
class LoadOlderMessagesEvent extends ConversationEvent {
  const LoadOlderMessagesEvent();
}

class SendMessageEvent extends ConversationEvent {
  final String text;

  const SendMessageEvent(this.text);

  @override
  List<Object?> get props => [text];
}
