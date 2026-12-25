import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_event.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';

/// The kinds of places in the manager's hands (the owner's ask, 2026-12-24):
/// read whole, one shown or hidden, moved, added or edited; every answer of
/// the server is the whole list.
void main() {
  late MockGetKindsUseCase getKinds;
  late MockSaveKindUseCase saveKind;
  late MockOrderKindsUseCase orderKinds;

  final restaurants = KindModel.fromJson(kindJson());
  final stores = KindModel.fromJson(kindJson(id: 2, storeType: 'store'));
  final hidden = KindModel.fromJson(
    kindJson(id: 2, storeType: 'store', isActive: false),
  );

  KindsBloc build() => KindsBloc(
    getKinds: getKinds,
    saveKind: saveKind,
    orderKinds: orderKinds,
  );

  KindsState listOf(
    List<Kind> kinds, {
    bool isSaving = false,
    bool saved = false,
    String? actionFailure,
  }) => KindsState(
    status: KindsStatus.loaded,
    kinds: kinds,
    isSaving: isSaving,
    saved: saved,
    actionFailure: actionFailure,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getKinds = MockGetKindsUseCase();
    saveKind = MockSaveKindUseCase();
    orderKinds = MockOrderKindsUseCase();
  });

  blocTest<KindsBloc, KindsState>(
    'reads the kinds',
    setUp: () => when(
      () => getKinds(const NoParameters()),
    ).thenAnswer((_) async => Right([restaurants, stores])),
    build: build,
    act: (bloc) => bloc.add(const LoadKindsEvent()),
    expect: () => [
      const KindsState(),
      listOf([restaurants, stores]),
    ],
  );

  blocTest<KindsBloc, KindsState>(
    'says why they could not be read',
    setUp: () => when(
      () => getKinds(any()),
    ).thenAnswer((_) async => const Left(ServerFailure('Refusé'))),
    build: build,
    act: (bloc) => bloc.add(const LoadKindsEvent()),
    expect: () => const [
      KindsState(),
      KindsState(status: KindsStatus.error, errorMessage: 'Refusé'),
    ],
  );

  const hide = KindDraft(id: 2, isActive: false);

  blocTest<KindsBloc, KindsState>(
    'hides one: the list is the server\'s answer',
    setUp: () => when(
      () => saveKind(hide),
    ).thenAnswer((_) async => Right([restaurants, hidden])),
    build: build,
    seed: () => listOf([restaurants, stores]),
    act: (bloc) => bloc.add(const SaveKindEvent(hide)),
    expect: () => [
      listOf([restaurants, stores], isSaving: true),
      listOf([restaurants, hidden], saved: true),
    ],
  );

  blocTest<KindsBloc, KindsState>(
    'a refusal leaves the list as it was, and says why',
    setUp: () => when(
      () => saveKind(any()),
    ).thenAnswer((_) async => const Left(ServerFailure('Au moins un'))),
    build: build,
    seed: () => listOf([restaurants]),
    act: (bloc) => bloc.add(const SaveKindEvent(hide)),
    expect: () => [
      listOf([restaurants], isSaving: true),
      listOf([restaurants], actionFailure: 'Au moins un'),
    ],
  );

  blocTest<KindsBloc, KindsState>(
    'one moved is in its new place at once',
    setUp: () => when(
      () => orderKinds([2, 1]),
    ).thenAnswer((_) async => Right([stores, restaurants])),
    build: build,
    seed: () => listOf([restaurants, stores]),
    act: (bloc) => bloc.add(const MoveKindEvent(0, 1)),
    expect: () => [
      listOf([stores, restaurants], isSaving: true),
      listOf([stores, restaurants]),
    ],
  );

  blocTest<KindsBloc, KindsState>(
    'and back in the old one when the server refuses',
    setUp: () => when(
      () => orderKinds(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('No network'))),
    build: build,
    seed: () => listOf([restaurants, stores]),
    act: (bloc) => bloc.add(const MoveKindEvent(1, 0)),
    expect: () => [
      listOf([stores, restaurants], isSaving: true),
      listOf([restaurants, stores], actionFailure: 'No network'),
    ],
  );

  blocTest<KindsBloc, KindsState>(
    'one change at a time: a second tap meanwhile sends nothing',
    setUp: () {
      final answer = Completer<Either<Failure, List<Kind>>>();
      when(() => saveKind(any())).thenAnswer((_) => answer.future);
    },
    build: build,
    seed: () => listOf([restaurants, stores]),
    act: (bloc) => bloc
      ..add(const SaveKindEvent(hide))
      ..add(const SaveKindEvent(hide))
      ..add(const MoveKindEvent(0, 1))
      ..add(const LoadKindsEvent()),
    verify: (_) {
      verify(() => saveKind(hide)).called(1);
      verifyNever(() => orderKinds(any()));
      verifyNever(() => getKinds(any()));
    },
  );

  blocTest<KindsBloc, KindsState>(
    'the form saved one: the list it closed with is shown',
    build: build,
    seed: () => listOf([restaurants]),
    act: (bloc) => bloc.add(KindsSavedEvent([restaurants, stores])),
    expect: () => [
      listOf([restaurants, stores]),
    ],
  );
}
