import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/messages/data/datasource/messages_remote_data_source.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:delivery_manager/features/messages/domain/repository/base_messages_repository.dart';

class MessagesRepositoryImpl implements BaseMessagesRepository {
  final BaseMessagesRemoteDataSource remoteDataSource;

  MessagesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ConversationsPage>> getConversations(int page) =>
      _guard(() => remoteDataSource.getConversations(page));

  @override
  Future<Either<Failure, void>> sendToEveryone(MessageToEveryone message) =>
      _guard(() => remoteDataSource.sendToEveryone(message));

  @override
  Future<Either<Failure, MessagesPage>> getConversation(
    int userId,
    int page,
  ) => _guard(() => remoteDataSource.getConversation(userId, page));

  @override
  Future<Either<Failure, Message>> sendMessage(int userId, String text) =>
      _guard(() => remoteDataSource.sendMessage(userId, text));

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } catch (error) {
      return Left(switch (error) {
        ServerException(:final message, :final errorCode) => ServerFailure(
          message,
          errorCode: errorCode,
        ),
        NetworkException(:final message) => NetworkFailure(message),
        _ => ServerFailure(error.toString()),
      });
    }
  }
}
