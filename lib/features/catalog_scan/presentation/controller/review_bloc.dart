import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Takes these [fields] of the check that waits (null for all it has), or
/// refuses it.
class DecideCheckEvent extends Equatable {
  final bool isTaken;
  final List<String>? fields;
  final String note;

  const DecideCheckEvent({
    required this.isTaken,
    this.fields,
    this.note = '',
  });

  @override
  List<Object?> get props => [isTaken, fields, note];
}

class ReviewState extends Equatable {
  final bool isDeciding;

  /// The check as the server keeps it once decided.
  final CatalogCheck? decided;
  final Failure? failure;

  const ReviewState({this.isDeciding = false, this.decided, this.failure});

  @override
  List<Object?> get props => [isDeciding, decided, failure];
}

/// A manager's decision on a check that waits.
class ReviewBloc extends Bloc<DecideCheckEvent, ReviewState> {
  ReviewBloc(BaseCatalogReviewRepository repository, {required int id})
    : super(const ReviewState()) {
    on<DecideCheckEvent>((event, emit) async {
      if (state.isDeciding || state.decided != null) return;
      emit(const ReviewState(isDeciding: true));
      final answer = await repository.decide(
        id,
        isTaken: event.isTaken,
        fields: event.fields,
        note: event.note,
      );
      emit(
        answer.fold(
          (failure) => ReviewState(failure: failure),
          (check) => ReviewState(decided: check),
        ),
      );
    });
  }
}
