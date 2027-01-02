import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reads the numbers: on opening, on a return, on a pull, on a retry.
class LoadProgressEvent extends Equatable {
  const LoadProgressEvent();

  @override
  List<Object?> get props => [];
}

class ProgressState extends Equatable {
  /// Null until it is read; the last numbers stay while they are read again.
  final CatalogProgress? progress;

  /// Why it could not be read.
  final String? failure;

  const ProgressState({this.progress, this.failure});

  @override
  List<Object?> get props => [progress, failure];
}

/// How far the catalog is verified.
class ProgressBloc extends Bloc<LoadProgressEvent, ProgressState> {
  ProgressBloc(BaseCatalogReviewRepository repository)
    : super(const ProgressState()) {
    on<LoadProgressEvent>((event, emit) async {
      emit(ProgressState(progress: state.progress));
      final answer = await repository.getProgress();
      emit(
        answer.fold(
          (failure) => ProgressState(
            progress: state.progress,
            failure: failure.message,
          ),
          (progress) => ProgressState(progress: progress),
        ),
      );
    });
  }
}
