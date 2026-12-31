import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/bank/data/datasource/bank_remote_data_source.dart';
import 'package:delivery_manager/features/bank/domain/entities/driver_balance.dart';
import 'package:delivery_manager/features/bank/domain/entities/transaction.dart';
import 'package:delivery_manager/features/bank/domain/repositories/base_bank_repository.dart';

class BankRepositoryImpl implements BaseBankRepository {
  final BankRemoteDataSource remoteDataSource;

  BankRepositoryImpl({required this.remoteDataSource});

  /// The reason a request failed, as the data source gives it: the server's,
  /// or the network's ("Exception: " stood before it on the pages).
  static Failure _failureOf(Object error) => switch (error) {
    ServerException(:final message, :final errorCode) => ServerFailure(
      message,
      errorCode: errorCode,
    ),
    NetworkException(:final message) => NetworkFailure(message),
    _ => ServerFailure(error.toString()),
  };

  @override
  Future<Either<Failure, DriverBalance>> getDriverBalance({
    String? from,
    String? to,
    String? counterpartyType,
    int? counterpartyId,
    String? side,
    int page = 1,
  }) async {
    try {
      final balance = await remoteDataSource.getDriverBalance(
        from: from,
        to: to,
        counterpartyType: counterpartyType,
        counterpartyId: counterpartyId,
        side: side,
        page: page,
      );
      return Right(balance);
    } catch (e) {
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, Transaction>> recordRestaurantPayment({
    required int restaurantId,
    required double amount,
    String? selectedPeriod,
    String? startDate,
    String? endDate,
    String? notes,
  }) async {
    try {
      final transaction = await remoteDataSource.recordRestaurantPayment(
        restaurantId: restaurantId,
        amount: amount,
        selectedPeriod: selectedPeriod,
        startDate: startDate,
        endDate: endDate,
        notes: notes,
      );
      return Right(transaction);
    } catch (e) {
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, Transaction>> recordPlatformPayment({
    int? restaurantId,
    int? driverId,
    required double amount,
    String? notes,
  }) async {
    try {
      return Right(
        await remoteDataSource.recordPlatformPayment(
          restaurantId: restaurantId,
          driverId: driverId,
          amount: amount,
          notes: notes,
        ),
      );
    } catch (e) {
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, Transaction>> recordSystemPayment({
    required int driverId,
    required double amount,
    String? notes,
  }) async {
    try {
      final transaction = await remoteDataSource.recordSystemPayment(
        driverId: driverId,
        amount: amount,
        notes: notes,
      );
      return Right(transaction);
    } catch (e) {
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> answerPayment({
    required int transactionId,
    required bool confirm,
    String? notes,
  }) async {
    try {
      await remoteDataSource.answerPayment(
        transactionId: transactionId,
        confirm: confirm,
        notes: notes,
      );
      return const Right(unit);
    } catch (e) {
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, PaginatedTransactions>> getTransactions({
    String? status,
    String? type,
    String? from,
    String? to,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final result = await remoteDataSource.getTransactions(
        status: status,
        type: type,
        from: from,
        to: to,
        page: page,
        perPage: perPage,
      );
      return Right(
        PaginatedTransactions(
          transactions: result.transactions,
          currentPage: result.currentPage,
          totalPages: result.totalPages,
          hasMore: result.hasMore,
          summary: result.summary,
          total: result.total,
        ),
      );
    } catch (e) {
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>>
  calculateRestaurantPaymentAmount({
    required int restaurantId,
    required String selectedPeriod,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final result = await remoteDataSource.calculateRestaurantPaymentAmount(
        restaurantId: restaurantId,
        selectedPeriod: selectedPeriod,
        startDate: startDate,
        endDate: endDate,
      );
      return Right(result);
    } catch (e) {
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> calculateSystemPaymentAmount({
    required int driverId,
    required String selectedPeriod,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final result = await remoteDataSource.calculateSystemPaymentAmount(
        driverId: driverId,
        selectedPeriod: selectedPeriod,
        startDate: startDate,
        endDate: endDate,
      );
      return Right(result);
    } catch (e) {
      return Left(_failureOf(e));
    }
  }
}
