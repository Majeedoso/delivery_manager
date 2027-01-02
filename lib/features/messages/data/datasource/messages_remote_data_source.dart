import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/messages/data/models/conversation_model.dart';
import 'package:delivery_manager/features/messages/data/models/message_model.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:dio/dio.dart';

abstract class BaseMessagesRemoteDataSource {
  Future<ConversationsPage> getConversations(int page);

  Future<void> sendToEveryone(MessageToEveryone message);

  Future<MessagesPage> getConversation(int userId, int page);

  Future<Message> sendMessage(int userId, String text);
}

/// The managers' side of the messages: `/manager/messages` lists them and
/// sends to everyone of an app, `/manager/messages/{id}` is one person's
/// conversation.
class MessagesRemoteDataSource implements BaseMessagesRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  MessagesRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<ConversationsPage> getConversations(int page) =>
      _ask('list the messages', () async {
        final response = await dio.get(
          ApiConstance.managerMessagesPath,
          queryParameters: {'page': page},
        );
        return conversationsPageFromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      });

  @override
  Future<void> sendToEveryone(MessageToEveryone message) =>
      _ask('send to everyone', () async {
        await dio.post(
          ApiConstance.managerMessagesPath,
          data: {
            'message': message.text,
            'apps': [for (final app in message.apps) app.name],
          },
        );
      });

  @override
  Future<MessagesPage> getConversation(int userId, int page) =>
      _ask('read a conversation', () async {
        final response = await dio.get(
          ApiConstance.managerConversationPath(userId),
          queryParameters: {'page': page},
        );
        return messagesPageFromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      });

  @override
  Future<Message> sendMessage(int userId, String text) =>
      _ask('send a message', () async {
        final response = await dio.post(
          ApiConstance.managerConversationPath(userId),
          data: {'message': text},
        );
        return messageFromJson(response.data['data'] as Map<String, dynamic>);
      });

  /// A failed [request] tells the server's reason, or that the network
  /// failed.
  Future<T> _ask<T>(String request, Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      _logger.error('MessagesRemoteDataSource: $request failed', error: e);
      throw requestFailureOf(e);
    }
  }
}
