import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/app_status/domain/usecases/apps_status_usecases.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_bloc.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_event.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGet extends Mock implements GetAppsStatusUseCase {}

class _MockSave extends Mock implements SaveAppsStatusUseCase {}

/// The apps' status page's state: the page as the server keeps it. A save
/// answers the page as it then stands, which replaces it; one that fails says
/// why while the page stays.
void main() {
  late _MockGet getAppsStatus;
  late _MockSave saveAppsStatus;

  final online = {for (final app in ManagedApp.values) app: AppStatus.online};
  final offline = {for (final app in ManagedApp.values) app: AppStatus.offline};
  final page = AppsStatus(apps: online, ordersInProgress: 2);
  final saved = AppsStatus(apps: offline, note: 'Back soon', ordersInProgress: 2);
  final loaded = AppsStatusState(status: AppsStatusLoad.loaded, appsStatus: page);

  setUpAll(() {
    registerFallbackValue(const NoParameters());
    registerFallbackValue(const SaveAppsStatusParameters(apps: {}));
  });

  setUp(() {
    getAppsStatus = _MockGet();
    saveAppsStatus = _MockSave();
  });

  AppsStatusBloc build() => AppsStatusBloc(
    getAppsStatus: getAppsStatus,
    saveAppsStatus: saveAppsStatus,
  );

  blocTest<AppsStatusBloc, AppsStatusState>(
    'the page is read',
    setUp: () =>
        when(() => getAppsStatus(any())).thenAnswer((_) async => Right(page)),
    build: build,
    act: (bloc) => bloc.add(const LoadAppsStatusEvent()),
    expect: () => [const AppsStatusState(), loaded],
  );

  blocTest<AppsStatusBloc, AppsStatusState>(
    'a page that cannot be read says why',
    setUp: () => when(() => getAppsStatus(any())).thenAnswer(
      (_) async => const Left(NetworkFailure('Network connection error')),
    ),
    build: build,
    act: (bloc) => bloc.add(const LoadAppsStatusEvent()),
    expect: () => [
      const AppsStatusState(),
      const AppsStatusState(
        status: AppsStatusLoad.error,
        errorMessage: 'Network connection error',
      ),
    ],
  );

  blocTest<AppsStatusBloc, AppsStatusState>(
    'saved: the five and the note go together, and the answer replaces the '
    'page',
    setUp: () => when(
      () => saveAppsStatus(any()),
    ).thenAnswer((_) async => Right(saved)),
    build: build,
    seed: () => loaded,
    act: (bloc) =>
        bloc.add(SaveAppsStatusEvent(apps: offline, note: 'Back soon')),
    expect: () => [
      loaded.copyWith(saving: true),
      loaded.copyWith(appsStatus: saved, saved: true),
    ],
    verify: (_) => verify(
      () => saveAppsStatus(
        SaveAppsStatusParameters(apps: offline, note: 'Back soon'),
      ),
    ).called(1),
  );

  blocTest<AppsStatusBloc, AppsStatusState>(
    'refused: the page stays, and says why once',
    setUp: () => when(() => saveAppsStatus(any())).thenAnswer(
      (_) async => const Left(ServerFailure('Validation failed')),
    ),
    build: build,
    seed: () => loaded,
    act: (bloc) async {
      bloc.add(SaveAppsStatusEvent(apps: offline));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ClearAppsStatusOutcomeEvent());
    },
    expect: () => [
      loaded.copyWith(saving: true),
      loaded.copyWith(saveFailure: 'Validation failed'),
      loaded,
    ],
  );

  blocTest<AppsStatusBloc, AppsStatusState>(
    'one save at a time: a second while one is sent is ignored',
    setUp: () {
      final answer = Completer<Either<Failure, AppsStatus>>();
      when(() => saveAppsStatus(any())).thenAnswer((_) => answer.future);
    },
    build: build,
    seed: () => loaded,
    act: (bloc) async {
      bloc.add(SaveAppsStatusEvent(apps: offline));
      await Future<void>.delayed(Duration.zero);
      bloc.add(SaveAppsStatusEvent(apps: offline));
    },
    expect: () => [loaded.copyWith(saving: true)],
    verify: (_) => verify(() => saveAppsStatus(any())).called(1),
  );
}
