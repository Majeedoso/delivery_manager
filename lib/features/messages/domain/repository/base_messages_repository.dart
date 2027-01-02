import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';

abstract class BaseMessagesRepository {
  Future<Either<Failure, ConversationsPage>> getConversations(int page);

  Future<Either<Failure, void>> sendToEveryone(MessageToEveryone message);

  Future<Either<Failure, MessagesPage>> getConversation(int userId, int page);

  Future<Either<Failure, Message>> sendMessage(int userId, String text);
}
