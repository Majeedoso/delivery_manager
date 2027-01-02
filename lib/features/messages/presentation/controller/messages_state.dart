import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:equatable/equatable.dart';

enum MessagesStatus { loading, loaded, error }

class MessagesState extends Equatable {
  final MessagesStatus status;

  /// The newest first.
  final List<Conversation> conversations;

  /// The last page read.
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  /// Why the list, or its next page, was not read.
  final String? failure;

  const MessagesState({
    this.status = MessagesStatus.loading,
    this.conversations = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.failure,
  });

  MessagesState copyWith({bool? isLoadingMore, String? failure}) =>
      MessagesState(
        status: status,
        conversations: conversations,
        page: page,
        hasMore: hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        // Of this change alone: the page says a failure once
        failure: failure,
      );

  @override
  List<Object?> get props => [
    status,
    conversations,
    page,
    hasMore,
    isLoadingMore,
    failure,
  ];
}
