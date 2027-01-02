import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One conversation between Hanya and a person, the same bloc in the six
/// apps: the newest messages, the older ones as they are scrolled to, and a
/// message sent.
class ConversationBloc extends Bloc<ConversationEvent, ConversationState> {
  /// A page of the conversation, the newest first.
  final Future<Either<Failure, MessagesPage>> Function(int page) getMessages;
  final Future<Either<Failure, Message>> Function(String text) sendMessage;

  /// What the server puts in a page.
  static const _perPage = 10;

  ConversationBloc({required this.getMessages, required this.sendMessage})
    : super(const ConversationState()) {
    on<LoadConversationEvent>(_onLoad);
    on<LoadOlderMessagesEvent>(_onLoadOlder);
    on<SendMessageEvent>(_onSend);
  }

  Future<void> _onLoad(
    LoadConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    if (!event.quiet) emit(const ConversationState());
    (await getMessages(1)).fold(
      (failure) {
        if (event.quiet) return;
        emit(
          ConversationState(
            status: ConversationStatus.error,
            failure: failure.message,
          ),
        );
      },
      (page) {
        final (shown, read) = (state.messages, page.messages);
        // More came than a page holds: those between would never be shown
        final begins =
            shown.isEmpty || (read.isNotEmpty && read.last.id > shown.first.id);
        emit(
          state.copyWith(
            status: ConversationStatus.loaded,
            messages: begins ? read : _merged(read),
            hasMore: begins ? page.hasMore : state.hasMore,
          ),
        );
      },
    );
  }

  Future<void> _onLoadOlder(
    LoadOlderMessagesEvent event,
    Emitter<ConversationState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingOlder) return;
    emit(state.copyWith(isLoadingOlder: true));
    // The page that holds the message after the last one shown, whatever came
    // since
    (await getMessages(state.messages.length ~/ _perPage + 1)).fold(
      (failure) =>
          emit(state.copyWith(isLoadingOlder: false, failure: failure.message)),
      (page) => emit(
        state.copyWith(
          messages: _merged(page.messages),
          hasMore: page.hasMore,
          isLoadingOlder: false,
        ),
      ),
    );
  }

  Future<void> _onSend(
    SendMessageEvent event,
    Emitter<ConversationState> emit,
  ) async {
    if (state.isSending) return;
    emit(state.copyWith(isSending: true));
    (await sendMessage(event.text)).fold(
      (failure) =>
          emit(state.copyWith(isSending: false, failure: failure.message)),
      (message) => emit(
        state.copyWith(messages: _merged([message]), isSending: false),
      ),
    );
  }

  /// The messages shown with [others], each once, the newest first.
  List<Message> _merged(List<Message> others) =>
      {
          for (final message in [...state.messages, ...others])
            message.id: message,
        }.values.toList()
        ..sort((a, b) => b.id.compareTo(a.id));
}
