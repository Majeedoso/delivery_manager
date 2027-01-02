import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// One conversation between Hanya and a person, the same bloc in the six
/// apps: the newest messages, the older ones as they are scrolled to, a
/// message sent, and the quiet reads while the page is open.
void main() {
  Message message(int id) => Message(
    id: id,
    body: 'Message $id',
    mine: id.isOdd,
    createdAt: DateTime(2027, 1, 1, 10, id),
  );
  List<Message> messages(int newest, int oldest) => [
    for (var id = newest; id >= oldest; id--) message(id),
  ];
  const offline = NetworkFailure('Network connection error');

  /// What the server answers, and what it was asked.
  late Map<int, Either<Failure, MessagesPage>> pages;
  late FutureOr<Either<Failure, Message>> sendAnswer;
  late List<int> read;
  late List<String> sent;

  setUp(() {
    pages = {};
    read = [];
    sent = [];
  });

  void serve(int page, List<Message> messages, {bool hasMore = false}) =>
      pages[page] = Right(MessagesPage(messages: messages, hasMore: hasMore));

  ConversationBloc build() => ConversationBloc(
    getMessages: (page) async {
      read.add(page);
      return pages[page]!;
    },
    sendMessage: (text) async {
      sent.add(text);
      return sendAnswer;
    },
  );

  ConversationState loaded(List<Message> messages, {bool hasMore = false}) =>
      ConversationState(
        status: ConversationStatus.loaded,
        messages: messages,
        hasMore: hasMore,
      );

  group('opening', () {
    blocTest<ConversationBloc, ConversationState>(
      'the newest ten, and whether older ones exist',
      setUp: () => serve(1, messages(20, 11), hasMore: true),
      build: build,
      act: (bloc) => bloc.add(const LoadConversationEvent()),
      expect: () => [
        const ConversationState(),
        loaded(messages(20, 11), hasMore: true),
      ],
    );

    blocTest<ConversationBloc, ConversationState>(
      'not read: says why',
      setUp: () => pages[1] = const Left(offline),
      build: build,
      act: (bloc) => bloc.add(const LoadConversationEvent()),
      expect: () => [
        const ConversationState(),
        ConversationState(
          status: ConversationStatus.error,
          failure: offline.message,
        ),
      ],
    );
  });

  group('the older ones', () {
    blocTest<ConversationBloc, ConversationState>(
      'follow those shown, each once',
      setUp: () => serve(2, messages(10, 1)),
      build: build,
      seed: () => loaded(messages(20, 11), hasMore: true),
      act: (bloc) => bloc.add(const LoadOlderMessagesEvent()),
      expect: () => [
        loaded(
          messages(20, 11),
          hasMore: true,
        ).copyWith(isLoadingOlder: true),
        loaded(messages(20, 1)),
      ],
      verify: (_) => expect(read, [2]),
    );

    // The pages are counted from the newest: each message that came since
    // pushes the older ones further
    blocTest<ConversationBloc, ConversationState>(
      'miss none and repeat none when messages came meanwhile',
      setUp: () => serve(2, messages(12, 3), hasMore: true),
      build: build,
      seed: () => loaded(messages(20, 9), hasMore: true),
      act: (bloc) => bloc.add(const LoadOlderMessagesEvent()),
      skip: 1,
      expect: () => [loaded(messages(20, 3), hasMore: true)],
      verify: (_) => expect(read, [2]),
    );

    blocTest<ConversationBloc, ConversationState>(
      'not read: says why, and the conversation stays',
      setUp: () => pages[2] = const Left(offline),
      build: build,
      seed: () => loaded(messages(20, 11), hasMore: true),
      act: (bloc) => bloc.add(const LoadOlderMessagesEvent()),
      skip: 1,
      expect: () => [
        loaded(
          messages(20, 11),
          hasMore: true,
        ).copyWith(failure: offline.message),
      ],
    );

    blocTest<ConversationBloc, ConversationState>(
      'none left, or already on their way: nothing is asked',
      build: build,
      seed: () => loaded(messages(3, 1)),
      act: (bloc) => bloc.add(const LoadOlderMessagesEvent()),
      expect: () => const <ConversationState>[],
      verify: (_) => expect(read, isEmpty),
    );
  });

  group('read again while it is open', () {
    blocTest<ConversationBloc, ConversationState>(
      'what came is added, and the older ones stay',
      setUp: () => serve(1, messages(22, 13), hasMore: true),
      build: build,
      seed: () => loaded(messages(20, 3)),
      act: (bloc) => bloc.add(const LoadConversationEvent(quiet: true)),
      // All the older ones are there: nothing more to read
      expect: () => [loaded(messages(22, 3))],
    );

    blocTest<ConversationBloc, ConversationState>(
      'more than ten came: it begins again from them, or those between would '
      'never be shown',
      setUp: () => serve(1, messages(40, 31), hasMore: true),
      build: build,
      seed: () => loaded(messages(20, 3)),
      act: (bloc) => bloc.add(const LoadConversationEvent(quiet: true)),
      expect: () => [loaded(messages(40, 31), hasMore: true)],
    );

    blocTest<ConversationBloc, ConversationState>(
      'a failure says nothing',
      setUp: () => pages[1] = const Left(offline),
      build: build,
      seed: () => loaded(messages(20, 11)),
      act: (bloc) => bloc.add(const LoadConversationEvent(quiet: true)),
      expect: () => const <ConversationState>[],
    );

    blocTest<ConversationBloc, ConversationState>(
      'it opens a conversation that could not be read before',
      setUp: () => serve(1, messages(2, 1)),
      build: build,
      seed: () => ConversationState(
        status: ConversationStatus.error,
        failure: offline.message,
      ),
      act: (bloc) => bloc.add(const LoadConversationEvent(quiet: true)),
      expect: () => [loaded(messages(2, 1))],
    );
  });

  group('a message', () {
    blocTest<ConversationBloc, ConversationState>(
      'sent, it is the newest',
      setUp: () => sendAnswer = Right(message(21)),
      build: build,
      seed: () => loaded(messages(20, 11), hasMore: true),
      act: (bloc) => bloc.add(const SendMessageEvent('Message 21')),
      expect: () => [
        loaded(messages(20, 11), hasMore: true).copyWith(isSending: true),
        loaded(messages(21, 11), hasMore: true),
      ],
      verify: (_) => expect(sent, ['Message 21']),
    );

    blocTest<ConversationBloc, ConversationState>(
      'refused: says why, and the conversation stays',
      setUp: () =>
          sendAnswer = const Left(ServerFailure('This account is not active.')),
      build: build,
      seed: () => loaded(messages(2, 1)),
      act: (bloc) => bloc.add(const SendMessageEvent('Hello')),
      expect: () => [
        loaded(messages(2, 1)).copyWith(isSending: true),
        loaded(messages(2, 1)).copyWith(failure: 'This account is not active.'),
      ],
    );

    test('goes once: a second tap while it is on its way sends nothing', () async {
      final onItsWay = Completer<Either<Failure, Message>>();
      sendAnswer = onItsWay.future;
      final bloc = build()..emit(loaded(messages(2, 1)));
      addTearDown(bloc.close);

      bloc.add(const SendMessageEvent('Message 3'));
      await pumpEventQueue();
      bloc.add(const SendMessageEvent('Message 3'));
      await pumpEventQueue();
      expect(bloc.state.isSending, isTrue);

      onItsWay.complete(Right(message(3)));
      await pumpEventQueue();
      expect(sent, ['Message 3']);
      expect(bloc.state, loaded(messages(3, 1)));
    });

    // The read began before the message left, and answers after it
    blocTest<ConversationBloc, ConversationState>(
      'the first one stays on the page when an earlier read knows nothing of it',
      setUp: () => serve(1, const []),
      build: build,
      seed: () => loaded(messages(1, 1)),
      act: (bloc) => bloc.add(const LoadConversationEvent(quiet: true)),
      expect: () => const <ConversationState>[],
    );
  });
}
