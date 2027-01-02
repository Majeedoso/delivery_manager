import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetConversations extends Mock implements GetConversationsUseCase {}

/// The manager's messages: a line for each person and for each message to
/// everyone, ten at a time as they are scrolled, read again when someone
/// answers.
void main() {
  late _MockGetConversations getConversations;

  Conversation line(int id, {int unread = 0}) => Conversation(
    person: (id: id, name: 'Person $id', app: ManagedApp.driver),
    app: ManagedApp.driver,
    body: 'Hello',
    mine: false,
    createdAt: DateTime(2027, 1, 1, 14, 5),
    unread: unread,
  );
  final toAllDrivers = Conversation(
    app: ManagedApp.driver,
    body: 'We are closed on Friday',
    mine: true,
    createdAt: DateTime(2027, 1, 1, 13, 50),
  );
  List<Conversation> lines(int from, int to) => [
    for (var id = from; id <= to; id++) line(id),
  ];
  const offline = NetworkFailure('Network connection error');

  setUp(() => getConversations = _MockGetConversations());

  void serve(int page, List<Conversation> lines, {bool hasMore = false}) =>
      when(() => getConversations(page)).thenAnswer(
        (_) async => Right(
          ConversationsPage(conversations: lines, unread: 0, hasMore: hasMore),
        ),
      );
  void fail(int page) => when(
    () => getConversations(page),
  ).thenAnswer((_) async => const Left(offline));

  MessagesBloc build() => MessagesBloc(getConversations: getConversations);

  MessagesState loaded(
    List<Conversation> lines, {
    int page = 1,
    bool hasMore = false,
  }) => MessagesState(
    status: MessagesStatus.loaded,
    conversations: lines,
    page: page,
    hasMore: hasMore,
  );

  blocTest<MessagesBloc, MessagesState>(
    'opens on the ten newest lines',
    setUp: () => serve(1, lines(1, 10), hasMore: true),
    build: build,
    act: (bloc) => bloc.add(const LoadMessagesEvent()),
    expect: () => [
      const MessagesState(),
      loaded(lines(1, 10), hasMore: true),
    ],
  );

  blocTest<MessagesBloc, MessagesState>(
    'not read: says why',
    setUp: () => fail(1),
    build: build,
    act: (bloc) => bloc.add(const LoadMessagesEvent()),
    expect: () => [
      const MessagesState(),
      MessagesState(status: MessagesStatus.error, failure: offline.message),
    ],
  );

  blocTest<MessagesBloc, MessagesState>(
    'the next page follows, each person once: one who wrote meanwhile pushed '
    'the others down',
    setUp: () => serve(2, [line(10), line(11), toAllDrivers]),
    build: build,
    seed: () => loaded(lines(1, 10), hasMore: true),
    act: (bloc) => bloc.add(const LoadMoreMessagesEvent()),
    expect: () => [
      loaded(lines(1, 10), hasMore: true).copyWith(isLoadingMore: true),
      loaded([...lines(1, 11), toAllDrivers], page: 2),
    ],
  );

  blocTest<MessagesBloc, MessagesState>(
    'a next page not read says why, and the list stays',
    setUp: () => fail(2),
    build: build,
    seed: () => loaded(lines(1, 10), hasMore: true),
    act: (bloc) => bloc.add(const LoadMoreMessagesEvent()),
    skip: 1,
    expect: () => [
      loaded(
        lines(1, 10),
        hasMore: true,
      ).copyWith(failure: offline.message),
    ],
  );

  blocTest<MessagesBloc, MessagesState>(
    'nothing more is asked after the last page',
    build: build,
    seed: () => loaded(lines(1, 3)),
    act: (bloc) => bloc.add(const LoadMoreMessagesEvent()),
    expect: () => const <MessagesState>[],
    verify: (_) => verifyNever(() => getConversations(any())),
  );

  group('read again on the way back, or as someone answers', () {
    blocTest<MessagesBloc, MessagesState>(
      'every page scrolled to, without a wait',
      setUp: () {
        serve(1, [line(12, unread: 1), ...lines(1, 9)], hasMore: true);
        serve(2, [line(10), line(11)]);
      },
      build: build,
      seed: () => loaded(lines(1, 12), page: 2),
      act: (bloc) => bloc.add(const LoadMessagesEvent(quiet: true)),
      expect: () => [
        loaded([line(12, unread: 1), ...lines(1, 11)], page: 2),
      ],
    );

    blocTest<MessagesBloc, MessagesState>(
      'a failure says nothing',
      setUp: () => fail(1),
      build: build,
      seed: () => loaded(lines(1, 3)),
      act: (bloc) => bloc.add(const LoadMessagesEvent(quiet: true)),
      expect: () => const <MessagesState>[],
    );

    test('a next page that answers after it is left out', () async {
      final nextPage = Completer<Either<Failure, ConversationsPage>>();
      when(() => getConversations(2)).thenAnswer((_) => nextPage.future);
      serve(1, [line(11), ...lines(1, 9)], hasMore: true);
      final bloc = build()..emit(loaded(lines(1, 10), hasMore: true));
      addTearDown(bloc.close);

      bloc.add(const LoadMoreMessagesEvent());
      await pumpEventQueue();
      bloc.add(const LoadMessagesEvent(quiet: true));
      await pumpEventQueue();
      nextPage.complete(
        Right(
          ConversationsPage(
            conversations: [line(11), line(12)],
            unread: 0,
            hasMore: false,
          ),
        ),
      );
      await pumpEventQueue();

      expect(bloc.state, loaded([line(11), ...lines(1, 9)], hasMore: true));
    });
  });
}
