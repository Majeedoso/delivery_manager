import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:equatable/equatable.dart';

enum ConversationStatus { loading, loaded, error }

class ConversationState extends Equatable {
  final ConversationStatus status;

  /// The newest first.
  final List<Message> messages;

  /// Whether older ones exist.
  final bool hasMore;
  final bool isLoadingOlder;
  final bool isSending;

  /// Why the last thing asked failed: the conversation or older messages not
  /// read, a message not sent.
  final String? failure;

  const ConversationState({
    this.status = ConversationStatus.loading,
    this.messages = const [],
    this.hasMore = false,
    this.isLoadingOlder = false,
    this.isSending = false,
    this.failure,
  });

  ConversationState copyWith({
    ConversationStatus? status,
    List<Message>? messages,
    bool? hasMore,
    bool? isLoadingOlder,
    bool? isSending,
    String? failure,
  }) => ConversationState(
    status: status ?? this.status,
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
    isSending: isSending ?? this.isSending,
    // Of this change alone: the page says a failure once
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    messages,
    hasMore,
    isLoadingOlder,
    isSending,
    failure,
  ];
}
