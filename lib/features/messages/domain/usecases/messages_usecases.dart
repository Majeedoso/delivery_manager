import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:delivery_manager/features/messages/domain/repository/base_messages_repository.dart';

/// A page of the messages: a line for each person, and for each message to
/// everyone.
class GetConversationsUseCase extends BaseUseCase<ConversationsPage, int> {
  final BaseMessagesRepository repository;

  GetConversationsUseCase(this.repository);

  @override
  Future<Either<Failure, ConversationsPage>> call(int parameters) =>
      repository.getConversations(parameters);
}

/// A message to everyone of the apps chosen, whose phones ring.
class SendToEveryoneUseCase extends BaseUseCase<void, MessageToEveryone> {
  final BaseMessagesRepository repository;

  SendToEveryoneUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(MessageToEveryone parameters) =>
      repository.sendToEveryone(parameters);
}

/// A page of one person's conversation: what they wrote is read.
class GetConversationUseCase
    extends BaseUseCase<MessagesPage, ({int userId, int page})> {
  final BaseMessagesRepository repository;

  GetConversationUseCase(this.repository);

  @override
  Future<Either<Failure, MessagesPage>> call(
    ({int userId, int page}) parameters,
  ) => repository.getConversation(parameters.userId, parameters.page);
}

/// A message to one person, whose phone rings.
class SendMessageUseCase
    extends BaseUseCase<Message, ({int userId, String text})> {
  final BaseMessagesRepository repository;

  SendMessageUseCase(this.repository);

  @override
  Future<Either<Failure, Message>> call(
    ({int userId, String text}) parameters,
  ) => repository.sendMessage(parameters.userId, parameters.text);
}
