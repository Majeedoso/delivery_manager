import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/messages/data/datasource/messages_remote_data_source.dart';
import 'package:delivery_manager/features/messages/data/repository/messages_repository_impl.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:delivery_manager/features/messages/domain/repository/base_messages_repository.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';
import '../messages_json.dart';

class _MockSource extends Mock implements BaseMessagesRemoteDataSource {}

class _MockRepository extends Mock implements BaseMessagesRepository {}

/// The manager's messages (the owner's ask, 2027-01-01), as the server lists
/// them (`/manager/messages`), and sends them to one person
/// (`/manager/messages/{id}`) or to everyone of an app.
void main() {
  const toEveryone = (
    apps: {ManagedApp.driver, ManagedApp.store},
    text: 'We are closed on Friday',
  );
  final message = Message(
    id: 7,
    body: 'We are closed on Friday',
    mine: true,
    createdAt: DateTime.utc(2027, 1, 1, 13, 5).toLocal(),
  );

  group('the server', () {
    late FakeBackend backend;
    late MessagesRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = MessagesRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('lists a line for each person and for each message to everyone, with '
        'the number of answers not read', () async {
      backend.reply('GET', '/manager/messages', body: ok({
        'unread': 3,
        'conversations': [
          {
            'user_id': 12,
            'name': 'Karim B.',
            'app': 'driver',
            'body': "I can't work tomorrow",
            'mine': false,
            'created_at': '2027-01-01T13:05:00.000000Z',
            'unread': 2,
          },
          {
            'user_id': null,
            'name': null,
            'app': 'store',
            'body': 'We are closed on Friday',
            'mine': true,
            'created_at': '2027-01-01T12:50:00.000000Z',
            'unread': 0,
          },
        ],
        'pagination': {
          'current_page': 2,
          'last_page': 3,
          'per_page': 10,
          'total': 24,
          'has_more_pages': true,
        },
      }));

      final page = await source.getConversations(2);

      expect(backend.last('GET', '/manager/messages').query, {'page': 2});
      expect(page.unread, 3);
      expect(page.hasMore, isTrue);
      expect(page.conversations, [
        Conversation(
          person: (id: 12, name: 'Karim B.', app: ManagedApp.driver),
          app: ManagedApp.driver,
          body: "I can't work tomorrow",
          mine: false,
          createdAt: DateTime.utc(2027, 1, 1, 13, 5).toLocal(),
          unread: 2,
        ),
        Conversation(
          app: ManagedApp.store,
          body: 'We are closed on Friday',
          mine: true,
          createdAt: DateTime.utc(2027, 1, 1, 12, 50).toLocal(),
        ),
      ]);
    });

    test('sends to everyone of the apps chosen', () async {
      backend.reply('POST', '/manager/messages', status: 201, body: ok(null));

      await source.sendToEveryone(toEveryone);

      expect(backend.last('POST', '/manager/messages').json, {
        'message': 'We are closed on Friday',
        'apps': ['driver', 'store'],
      });
    });

    test('gives one person\'s conversation, page by page', () async {
      backend.reply(
        'GET',
        '/manager/messages/12',
        body: messagesJson([messageJson(id: 7, mine: true)], hasMore: true),
      );

      final page = await source.getConversation(12, 2);

      expect(backend.last('GET', '/manager/messages/12').query, {'page': 2});
      expect(page, MessagesPage(messages: [message], hasMore: true));
    });

    test('sends to one person, and gives the message back', () async {
      backend.reply(
        'POST',
        '/manager/messages/12',
        status: 201,
        body: ok(messageJson(id: 7, mine: true)),
      );

      final sent = await source.sendMessage(12, 'We are closed on Friday');

      expect(backend.last('POST', '/manager/messages/12').json, {
        'message': 'We are closed on Friday',
      });
      expect(sent, message);
    });

    test('offline: the network failed', () async {
      backend.fail(
        'GET',
        '/manager/messages',
        DioExceptionType.connectionError,
      );

      await expectLater(
        source.getConversations(1),
        throwsA(isA<NetworkException>()),
      );
    });

    test('a refusal says why', () async {
      const reason = 'This account is not active: it cannot be written to.';
      backend.reply(
        'POST',
        '/manager/messages/12',
        status: 404,
        body: failure(reason),
      );

      await expectLater(
        source.sendMessage(12, 'Hello'),
        throwsA(
          isA<ServerException>().having((e) => e.message, 'message', reason),
        ),
      );
    });
  });

  group('the repository', () {
    late _MockSource source;
    late MessagesRepositoryImpl repository;

    setUp(() {
      source = _MockSource();
      repository = MessagesRepositoryImpl(remoteDataSource: source);
    });

    test('gives what the server gave', () async {
      when(
        () => source.sendMessage(12, 'Hello'),
      ).thenAnswer((_) async => message);

      expect(
        await repository.sendMessage(12, 'Hello'),
        Right<Failure, Message>(message),
      );
    });

    test('a refusal and a lost network are failures', () async {
      when(
        () => source.getConversations(1),
      ).thenThrow(const ServerException(message: 'No'));
      when(
        () => source.sendToEveryone(toEveryone),
      ).thenThrow(const NetworkException(message: 'Network connection error'));

      expect(
        await repository.getConversations(1),
        const Left<Failure, ConversationsPage>(ServerFailure('No')),
      );
      expect(
        await repository.sendToEveryone(toEveryone),
        const Left<Failure, void>(NetworkFailure('Network connection error')),
      );
    });
  });

  group('the use cases hand over what they are given', () {
    late _MockRepository repository;

    setUp(() => repository = _MockRepository());

    test('the list', () => expectPassThrough<ConversationsPage>(
      stub: (answer) => when(
        () => repository.getConversations(2),
      ).thenAnswer((_) async => answer),
      run: () => GetConversationsUseCase(repository)(2),
      value: const ConversationsPage(
        conversations: [],
        unread: 0,
        hasMore: false,
      ),
      verifyForwarded: () =>
          verify(() => repository.getConversations(2)).called(1),
    ));

    test('a message to everyone', () => expectPassThrough<void>(
      stub: (answer) => when(
        () => repository.sendToEveryone(toEveryone),
      ).thenAnswer((_) async => answer),
      run: () => SendToEveryoneUseCase(repository)(toEveryone),
      value: null,
      verifyForwarded: () =>
          verify(() => repository.sendToEveryone(toEveryone)).called(1),
    ));

    test('a conversation', () => expectPassThrough<MessagesPage>(
      stub: (answer) => when(
        () => repository.getConversation(12, 2),
      ).thenAnswer((_) async => answer),
      run: () => GetConversationUseCase(repository)((userId: 12, page: 2)),
      value: MessagesPage(messages: [message], hasMore: false),
      verifyForwarded: () =>
          verify(() => repository.getConversation(12, 2)).called(1),
    ));

    test('a message to one person', () => expectPassThrough<Message>(
      stub: (answer) => when(
        () => repository.sendMessage(12, 'Hello'),
      ).thenAnswer((_) async => answer),
      run: () => SendMessageUseCase(repository)((userId: 12, text: 'Hello')),
      value: message,
      verifyForwarded: () =>
          verify(() => repository.sendMessage(12, 'Hello')).called(1),
    ));
  });
}
