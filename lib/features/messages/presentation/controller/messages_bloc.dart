import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The manager's messages (the owner's ask, 2027-01-01): a line for each
/// person and for each message to everyone, ten at a time as they are
/// scrolled.
class MessagesBloc extends Bloc<MessagesEvent, MessagesState> {
  final GetConversationsUseCase getConversations;

  MessagesBloc({required this.getConversations})
    : super(const MessagesState()) {
    on<LoadMessagesEvent>(_onLoad);
    on<LoadMoreMessagesEvent>(_onLoadMore);
  }

  Future<void> _onLoad(
    LoadMessagesEvent event,
    Emitter<MessagesState> emit,
  ) async {
    if (!event.quiet) emit(const MessagesState());
    final last = state.page;
    final lines = <Conversation>[];
    for (var page = 1; page <= last; page++) {
      final answer = await getConversations(page);
      final read = answer.fold((failure) {
        if (!event.quiet) {
          emit(
            MessagesState(
              status: MessagesStatus.error,
              failure: failure.message,
            ),
          );
        }
        return null;
      }, (read) => read);
      if (read == null) return;

      lines.addAll(read.conversations);
      if (page == last || !read.hasMore) {
        emit(
          MessagesState(
            status: MessagesStatus.loaded,
            conversations: _once(lines),
            page: page,
            hasMore: read.hasMore,
          ),
        );
        return;
      }
    }
  }

  Future<void> _onLoadMore(
    LoadMoreMessagesEvent event,
    Emitter<MessagesState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;
    final shown = state.conversations;
    final next = state.page + 1;
    emit(state.copyWith(isLoadingMore: true));

    final answer = await getConversations(next);
    // The list was read again meanwhile
    if (!identical(shown, state.conversations)) return;
    answer.fold(
      (failure) =>
          emit(state.copyWith(isLoadingMore: false, failure: failure.message)),
      (read) => emit(
        MessagesState(
          status: MessagesStatus.loaded,
          conversations: _once([...shown, ...read.conversations]),
          page: next,
          hasMore: read.hasMore,
        ),
      ),
    );
  }

  /// Each person once: one who wrote between two pages pushed the others
  /// down.
  static List<Conversation> _once(List<Conversation> lines) {
    final seen = <Object>{};
    return [
      for (final line in lines)
        if (seen.add(line.person?.id ?? line)) line,
    ];
  }
}
