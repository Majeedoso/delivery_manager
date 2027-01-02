import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class PagedEvent extends Equatable {
  const PagedEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the first page: on opening, on a return, on a pull, on a retry.
class LoadRowsEvent extends PagedEvent {
  const LoadRowsEvent();
}

/// Reads the next page as the list is scrolled.
class LoadMoreRowsEvent extends PagedEvent {
  const LoadMoreRowsEvent();
}

class PagedState<T> extends Equatable {
  /// Null until the first page is read.
  final List<T>? rows;

  /// The last page read.
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  /// Why the list, or its next page, could not be read.
  final String? failure;

  const PagedState({
    this.rows,
    this.page = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.failure,
  });

  @override
  List<Object?> get props => [rows, page, hasMore, isLoadingMore, failure];
}

/// A list read 10 at a time as it is scrolled: the checks of the catalog, the
/// visits to the shops.
class PagedBloc<T> extends Bloc<PagedEvent, PagedState<T>> {
  final Future<Either<Failure, Rows<T>>> Function(int page) read;

  /// Counts the pages asked for: an answer to an older one is dropped.
  int _asked = 0;

  PagedBloc(this.read) : super(PagedState<T>()) {
    on<LoadRowsEvent>((event, emit) async {
      emit(PagedState<T>());
      await _read(1, emit);
    });
    on<LoadMoreRowsEvent>((event, emit) async {
      if (!state.hasMore || state.isLoadingMore) return;
      emit(
        PagedState(
          rows: state.rows,
          page: state.page,
          hasMore: true,
          isLoadingMore: true,
        ),
      );
      await _read(state.page + 1, emit);
    });
  }

  Future<void> _read(int page, Emitter<PagedState<T>> emit) async {
    final asked = ++_asked;
    final answer = await read(page);
    if (asked != _asked) return;
    emit(
      answer.fold(
        (failure) => PagedState(
          rows: state.rows,
          page: state.page,
          hasMore: state.hasMore,
          failure: failure.message,
        ),
        (read) => PagedState(
          // (a new row pushes the last one to the next page)
          rows: {...?state.rows, ...read.items}.toList(),
          page: page,
          hasMore: read.hasMore,
        ),
      ),
    );
  }
}
