import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/paged_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/progress_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/review_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

/// The pages that read the checks at the office (the owner's plan,
/// 2027-01-02): a list read 10 at a time, a decision, the progress.
void main() {
  const down = ServerFailure('Serveur indisponible');

  group('a list read as it is scrolled', () {
    late List<int> asked;
    late Map<int, Either<Failure, Rows<String>>> pages;

    setUp(() {
      asked = [];
      pages = {
        1: const Right(Rows(['a', 'b'], hasMore: true)),
        2: const Right(Rows(['c'])),
      };
    });

    PagedBloc<String> build() => PagedBloc((page) async {
      asked.add(page);
      return pages[page]!;
    });

    const first = PagedState(rows: ['a', 'b'], page: 1, hasMore: true);
    const more = PagedState(
      rows: ['a', 'b'],
      page: 1,
      hasMore: true,
      isLoadingMore: true,
    );

    blocTest<PagedBloc<String>, PagedState<String>>(
      'opens on its first page, then adds the next one, and stops at the last',
      build: build,
      act: (bloc) async {
        bloc.add(const LoadRowsEvent());
        await pumpEventQueue();
        bloc.add(const LoadMoreRowsEvent());
        await pumpEventQueue();
        bloc.add(const LoadMoreRowsEvent());
      },
      expect: () => const [
        PagedState<String>(),
        first,
        more,
        PagedState(rows: ['a', 'b', 'c'], page: 2),
      ],
      verify: (_) => expect(asked, [1, 2]),
    );

    blocTest<PagedBloc<String>, PagedState<String>>(
      'a row that a new one pushed to the next page is shown once',
      setUp: () => pages[2] = const Right(Rows(['b', 'c'])),
      build: build,
      seed: () => first,
      act: (bloc) => bloc.add(const LoadMoreRowsEvent()),
      skip: 1,
      expect: () => const [PagedState(rows: ['a', 'b', 'c'], page: 2)],
    );

    blocTest<PagedBloc<String>, PagedState<String>>(
      'the next page is asked for once while it is on its way',
      build: () => PagedBloc((page) {
        asked.add(page);
        return Completer<Either<Failure, Rows<String>>>().future;
      }),
      seed: () => first,
      act: (bloc) => bloc
        ..add(const LoadMoreRowsEvent())
        ..add(const LoadMoreRowsEvent()),
      verify: (_) => expect(asked, [2]),
    );

    blocTest<PagedBloc<String>, PagedState<String>>(
      'not read: says why',
      setUp: () => pages[1] = const Left(down),
      build: build,
      act: (bloc) => bloc.add(const LoadRowsEvent()),
      expect: () => const [
        PagedState<String>(),
        PagedState<String>(failure: 'Serveur indisponible'),
      ],
    );

    blocTest<PagedBloc<String>, PagedState<String>>(
      'a next page not read leaves the others, and may be asked again',
      setUp: () => pages[2] = const Left(down),
      build: build,
      seed: () => first,
      act: (bloc) async {
        bloc.add(const LoadMoreRowsEvent());
        await pumpEventQueue();
        bloc.add(const LoadMoreRowsEvent());
      },
      expect: () => const [
        more,
        PagedState(
          rows: ['a', 'b'],
          page: 1,
          hasMore: true,
          failure: 'Serveur indisponible',
        ),
        more,
        PagedState(
          rows: ['a', 'b'],
          page: 1,
          hasMore: true,
          failure: 'Serveur indisponible',
        ),
      ],
      verify: (_) => expect(asked, [2, 2]),
    );

    test('read again while a page is on its way: the old answer is '
        'dropped', () async {
      final late = Completer<Either<Failure, Rows<String>>>();
      var reads = 0;
      final bloc = PagedBloc<String>(
        (page) => ++reads == 1
            ? late.future
            : Future.value(const Right(Rows(['new']))),
      );
      bloc.add(const LoadRowsEvent());
      await pumpEventQueue();
      bloc.add(const LoadRowsEvent());
      await pumpEventQueue();
      late.complete(const Right(Rows(['old'])));
      await pumpEventQueue();

      expect(bloc.state.rows, ['new']);
      await bloc.close();
    });
  });

  group('a decision', () {
    late MockCatalogReviewRepository repository;
    final check = CatalogCheck(
      id: 31,
      result: CheckResult.corrected,
      checkedAt: DateTime(2027, 1, 10),
    );

    setUp(() => repository = MockCatalogReviewRepository());

    void answers(Future<Either<Failure, CatalogCheck>> Function() answer) =>
        when(
          () => repository.decide(
            31,
            isTaken: any(named: 'isTaken'),
            fields: any(named: 'fields'),
            note: any(named: 'note'),
          ),
        ).thenAnswer((_) => answer());

    blocTest<ReviewBloc, ReviewState>(
      'is sent once, however many times the button is pressed',
      setUp: () => answers(() async => Right(check)),
      build: () => ReviewBloc(repository, id: 31),
      act: (bloc) => bloc
        ..add(const DecideCheckEvent(isTaken: true, fields: ['name']))
        ..add(const DecideCheckEvent(isTaken: false)),
      expect: () => [
        const ReviewState(isDeciding: true),
        ReviewState(decided: check),
      ],
      verify: (_) => verify(
        () => repository.decide(31, isTaken: true, fields: ['name'], note: ''),
      ).called(1),
    );

    blocTest<ReviewBloc, ReviewState>(
      'refused: says why, and may be taken again',
      setUp: () => answers(() async => const Left(down)),
      build: () => ReviewBloc(repository, id: 31),
      act: (bloc) async {
        bloc.add(const DecideCheckEvent(isTaken: false, note: 'Non'));
        await pumpEventQueue();
        bloc.add(const DecideCheckEvent(isTaken: false, note: 'Non'));
      },
      expect: () => const [
        ReviewState(isDeciding: true),
        ReviewState(failure: down),
        ReviewState(isDeciding: true),
        ReviewState(failure: down),
      ],
    );
  });

  group('the progress', () {
    late MockCatalogReviewRepository repository;
    const progress = CatalogProgress(waiting: 2);

    setUp(() => repository = MockCatalogReviewRepository());

    blocTest<ProgressBloc, ProgressState>(
      'is read, and read again without leaving the page empty',
      setUp: () => when(
        repository.getProgress,
      ).thenAnswer((_) async => const Right(progress)),
      build: () => ProgressBloc(repository),
      seed: () => const ProgressState(progress: CatalogProgress(waiting: 3)),
      act: (bloc) => bloc.add(const LoadProgressEvent()),
      expect: () => const [ProgressState(progress: progress)],
    );

    blocTest<ProgressBloc, ProgressState>(
      'not read: says why, and tries again',
      setUp: () => when(
        repository.getProgress,
      ).thenAnswer((_) async => const Left(down)),
      build: () => ProgressBloc(repository),
      act: (bloc) async {
        bloc.add(const LoadProgressEvent());
        await pumpEventQueue();
        bloc.add(const LoadProgressEvent());
      },
      expect: () => const [
        ProgressState(),
        ProgressState(failure: 'Serveur indisponible'),
        ProgressState(),
        ProgressState(failure: 'Serveur indisponible'),
      ],
    );
  });
}
