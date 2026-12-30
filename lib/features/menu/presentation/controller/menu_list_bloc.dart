import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One of a restaurant's lists in the manager's hands (the owner's ask,
/// 2026-12-30): read whole, and changed once at a time. A list's page and a
/// row's form each hold their own.
abstract class MenuListBloc<T extends MenuRow>
    extends Bloc<MenuListEvent, MenuListState<T>> {
  MenuListBloc() : super(MenuListState<T>()) {
    on<LoadMenuListEvent>(_onLoad);
    on<MoveMenuRowEvent>(_onMove);
    on<DeleteMenuRowEvent>(
      (event, emit) => change(emit, () => delete(event.id), isDelete: true),
    );
  }

  /// How many changes were sent: a list asked for before one may not have it,
  /// and is read again.
  int _changes = 0;

  /// The list is to be read once the change on its way is answered.
  bool _readAfter = false;

  Future<Either<Failure, List<T>>> read();

  /// Puts the whole list in this order.
  Future<Either<Failure, Object>> order(List<int> ids);

  Future<Either<Failure, Object>> delete(int id);

  /// A list already shown stays while it is read again.
  Future<void> _onLoad(
    LoadMenuListEvent event,
    Emitter<MenuListState<T>> emit,
  ) async {
    if (state.isSaving) {
      _readAfter = true;
      return;
    }
    final isShown = state.status == MenuListStatus.loaded;
    emit(isShown ? state.copyWith() : MenuListState<T>());

    final changes = _changes;
    final result = await read();
    if (changes != _changes) return _onLoad(event, emit);
    emit(
      result.fold(
        (failure) => isShown
            ? state.copyWith(actionFailure: failure.message)
            : MenuListState<T>(
                status: MenuListStatus.error,
                errorMessage: failure.message,
              ),
        (rows) => state.copyWith(status: MenuListStatus.loaded, rows: rows),
      ),
    );
  }

  Future<void> _onMove(
    MoveMenuRowEvent event,
    Emitter<MenuListState<T>> emit,
  ) {
    final moved = [...state.rows];
    moved.insert(event.to, moved.removeAt(event.from));
    return change(
      emit,
      () => order([for (final row in moved) row.id]),
      meanwhile: moved,
    );
  }

  /// One change at a time: shown at once ([meanwhile]), and put back if the
  /// server refuses it. The answer is the whole list, the row saved, or only
  /// that it is done.
  @protected
  Future<void> change(
    Emitter<MenuListState<T>> emit,
    Future<Either<Failure, Object>> Function() send, {
    List<T>? meanwhile,
    bool isDelete = false,
  }) async {
    if (state.isSaving) return;
    _changes++;
    final before = state.rows;
    emit(state.copyWith(rows: meanwhile, isSaving: true));

    final result = await send();
    emit(
      result.fold(
        (failure) => state.copyWith(
          rows: before,
          isSaving: false,
          actionFailure: failure.message,
        ),
        (answer) => state.copyWith(
          rows: answer is List<T> ? answer : null,
          isSaving: false,
          saved: answer is T ? answer : null,
          isDeleted: isDelete,
        ),
      ),
    );
    if (_readAfter) {
      _readAfter = false;
      await _onLoad(const LoadMenuListEvent(), emit);
    }
  }
}
