import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/kinds/domain/usecases/kinds_usecases.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/domain/usecases/store_categories_usecases.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The categories of the shops' products (the owner's ask, 2026-12-27): read
/// whole, moved, and one added, edited or deleted by the form. Each page
/// holds its own bloc.
class StoreCategoriesBloc
    extends Bloc<StoreCategoriesEvent, StoreCategoriesState> {
  final GetStoreCategoriesUseCase getCategories;
  final GetKindsUseCase getKinds;
  final SaveStoreCategoryUseCase saveCategory;
  final OrderStoreCategoriesUseCase orderCategories;
  final DeleteStoreCategoryUseCase deleteCategory;

  StoreCategoriesBloc({
    required this.getCategories,
    required this.getKinds,
    required this.saveCategory,
    required this.orderCategories,
    required this.deleteCategory,
  }) : super(const StoreCategoriesState()) {
    on<LoadStoreCategoriesEvent>(_onLoad);
    on<SaveStoreCategoryEvent>(
      (event, emit) =>
          _change(emit, () => saveCategory(event.draft), saved: true),
    );
    on<DeleteStoreCategoryEvent>(
      (event, emit) =>
          _change(emit, () => deleteCategory(event.id), saved: true),
    );
    on<MoveStoreCategoryEvent>(_onMove);
  }

  /// A list already shown stays while it is read again.
  Future<void> _onLoad(
    LoadStoreCategoriesEvent event,
    Emitter<StoreCategoriesState> emit,
  ) async {
    if (state.isSaving) return;
    final isShown = state.status == StoreCategoriesStatus.loaded;
    if (!isShown) emit(const StoreCategoriesState());

    final (categories, kinds) = await (
      getCategories(const NoParameters()),
      getKinds(const NoParameters()),
    ).wait;
    emit(
      categories
          .flatMap((all) => kinds.map((places) => (all, places)))
          .fold(
            (failure) => isShown
                ? state.copyWith(actionFailure: failure.message)
                : StoreCategoriesState(
                    status: StoreCategoriesStatus.error,
                    errorMessage: failure.message,
                  ),
            (read) => state.copyWith(
              status: StoreCategoriesStatus.loaded,
              categories: read.$1,
              kinds: [
                for (final kind in read.$2)
                  if (kind.isStore) kind,
              ],
            ),
          ),
    );
  }

  /// In its new place at once, and back in the old one if the server refuses.
  Future<void> _onMove(
    MoveStoreCategoryEvent event,
    Emitter<StoreCategoriesState> emit,
  ) {
    final moved = [...state.categories];
    moved.insert(event.to, moved.removeAt(event.from));
    return _change(
      emit,
      () => orderCategories([for (final category in moved) category.id]),
      meanwhile: moved,
    );
  }

  /// One change at a time; its answer is the whole list.
  Future<void> _change(
    Emitter<StoreCategoriesState> emit,
    Future<Either<Failure, List<StoreCategory>>> Function() send, {
    List<StoreCategory>? meanwhile,
    bool saved = false,
  }) async {
    if (state.isSaving) return;
    final before = state.categories;
    emit(state.copyWith(categories: meanwhile, isSaving: true));

    final result = await send();
    emit(
      result.fold(
        (failure) => state.copyWith(
          categories: before,
          isSaving: false,
          actionFailure: failure.message,
        ),
        (categories) => state.copyWith(
          categories: categories,
          isSaving: false,
          saved: saved,
        ),
      ),
    );
  }
}
