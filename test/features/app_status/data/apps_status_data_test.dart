import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/app_status/data/datasource/apps_status_remote_data_source.dart';
import 'package:delivery_manager/features/app_status/data/models/apps_status_model.dart';
import 'package:delivery_manager/features/app_status/data/repository/apps_status_repository_impl.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/app_status/domain/repository/base_apps_status_repository.dart';
import 'package:delivery_manager/features/app_status/domain/usecases/apps_status_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock implements BaseAppsStatusRemoteDataSource {}

class _MockRepository extends Mock implements BaseAppsStatusRepository {}

/// The apps' status (the owner's ask, 2026-12-25), as the server's
/// `/manager/app-status` keeps it (AppStatusController): each of the five
/// apps Online, Offline or Preview, the Offline screen's note, and the orders
/// in progress. A save sends the five whole and answers the page.
void main() {
  const path = '/manager/app-status';
  const apps = {
    ManagedApp.customer: AppStatus.offline,
    ManagedApp.restaurant: AppStatus.preview,
    ManagedApp.store: AppStatus.preview,
    ManagedApp.driver: AppStatus.online,
    ManagedApp.operator: AppStatus.online,
  };
  const page = AppsStatus(
    apps: apps,
    note: 'Back at 14:00',
    ordersInProgress: 3,
  );
  Map<String, dynamic> pageJson({
    Map<String, dynamic>? appsJson,
    String? note = 'Back at 14:00',
    int orders = 3,
  }) => ok({
    'apps':
        appsJson ??
        {
          'customer': 'offline',
          'restaurant': 'preview',
          'store': 'preview',
          'driver': 'online',
          'operator': 'online',
        },
    'note': note,
    'orders_in_progress': orders,
  }, message: 'Apps status retrieved successfully');

  group('the page', () {
    test('reads each app, the note and the orders in progress', () {
      expect(appsStatusFromJson(pageJson()['data']), page);
    });

    test('an app the answer leaves out, or one it names a status the app '
        'does not know, reads Online, as the server treats it', () {
      final read = appsStatusFromJson(
        pageJson(appsJson: {'customer': 'closed'}, note: null, orders: 0)['data'],
      );

      expect(read.apps.values.toSet(), {AppStatus.online});
      expect(read.note, isNull);
      expect(read.all, AppStatus.online);
    });

    test('all apps share a status, or none while they differ', () {
      expect(page.all, isNull);
      expect(
        AppsStatus(
          apps: {for (final app in ManagedApp.values) app: AppStatus.preview},
        ).all,
        AppStatus.preview,
      );
    });

    test('the five are sent whole, with the note', () {
      expect(appsStatusBody(apps, null), {
        'apps': {
          'customer': 'offline',
          'restaurant': 'preview',
          'store': 'preview',
          'driver': 'online',
          'operator': 'online',
        },
        'note': null,
      });
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late AppsStatusRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = AppsStatusRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('reads the page', () async {
      backend.reply('GET', path, body: pageJson());

      expect(await source.getAppsStatus(), page);
    });

    test('saves the five and the note, and reads back the page', () async {
      backend.reply('PUT', path, body: pageJson());

      expect(await source.saveAppsStatus(apps, 'Back at 14:00'), page);
      expect(backend.last('PUT', path).json, appsStatusBody(apps, 'Back at 14:00'));
    });

    test('offline: the network failed', () async {
      backend.fail('GET', path, DioExceptionType.connectionError);

      await expectLater(
        source.getAppsStatus(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('a note the server refuses says why', () async {
      const tooLong = 'The message can be at most 500 characters.';
      backend.reply(
        'PUT',
        path,
        status: 422,
        body: validationError({
          'note': [tooLong],
        }),
      );

      await expectLater(
        source.saveAppsStatus(apps, 'x' * 501),
        throwsA(
          isA<ServerException>().having((e) => e.message, 'message', tooLong),
        ),
      );
    });
  });

  group('the repository', () {
    late _MockSource source;
    late AppsStatusRepositoryImpl repository;

    setUp(() {
      source = _MockSource();
      repository = AppsStatusRepositoryImpl(remoteDataSource: source);
    });

    test('passes the page through', () async {
      when(() => source.getAppsStatus()).thenAnswer((_) async => page);
      when(
        () => source.saveAppsStatus(apps, null),
      ).thenAnswer((_) async => page);

      expect(await repository.getAppsStatus(), const Right<Failure, AppsStatus>(page));
      expect(
        await repository.saveAppsStatus(apps, null),
        const Right<Failure, AppsStatus>(page),
      );
    });

    test('a server\'s reason is a server failure; the network a network '
        'failure', () async {
      when(() => source.saveAppsStatus(apps, null)).thenAnswer(
        (_) async => throw const ServerException(message: 'Validation failed'),
      );
      when(() => source.getAppsStatus()).thenAnswer(
        (_) async =>
            throw const NetworkException(message: 'Network connection error'),
      );

      expect(
        await repository.saveAppsStatus(apps, null),
        const Left<Failure, AppsStatus>(ServerFailure('Validation failed')),
      );
      expect(
        await repository.getAppsStatus(),
        const Left<Failure, AppsStatus>(
          NetworkFailure('Network connection error'),
        ),
      );
    });
  });

  group('the use cases', () {
    late _MockRepository repository;

    setUp(() => repository = _MockRepository());

    test('get the page', () async {
      await expectPassThrough<AppsStatus>(
        stub: (answer) => when(
          () => repository.getAppsStatus(),
        ).thenAnswer((_) async => answer),
        run: () => GetAppsStatusUseCase(repository)(const NoParameters()),
        value: page,
        verifyForwarded: () => verify(() => repository.getAppsStatus()),
      );
    });

    test('save the five and the note', () async {
      await expectPassThrough<AppsStatus>(
        stub: (answer) => when(
          () => repository.saveAppsStatus(apps, 'Back'),
        ).thenAnswer((_) async => answer),
        run: () => SaveAppsStatusUseCase(repository)(
          const SaveAppsStatusParameters(apps: apps, note: 'Back'),
        ),
        value: page,
        verifyForwarded: () =>
            verify(() => repository.saveAppsStatus(apps, 'Back')),
      );
    });
  });
}
