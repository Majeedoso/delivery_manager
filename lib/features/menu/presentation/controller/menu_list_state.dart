import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:equatable/equatable.dart';

enum MenuListStatus { loading, loaded, error }

class MenuListState<T extends MenuRow> extends Equatable {
  final MenuListStatus status;

  /// In their order.
  final List<T> rows;

  /// Why the list could not be read.
  final String? errorMessage;

  /// A change is on its way: nothing else changes until it is answered.
  final bool isSaving;

  /// The row just saved, as the server answers it. With [actionFailure], a
  /// dish that is saved but whose options are not.
  final T? saved;

  /// A row was just deleted.
  final bool isDeleted;

  /// Why a change was refused: the page stays, and says it once.
  final String? actionFailure;

  const MenuListState({
    this.status = MenuListStatus.loading,
    this.rows = const [],
    this.errorMessage,
    this.isSaving = false,
    this.saved,
    this.isDeleted = false,
    this.actionFailure,
  });

  /// A copy with these changes; what is said once is not kept.
  MenuListState<T> copyWith({
    MenuListStatus? status,
    List<T>? rows,
    bool? isSaving,
    T? saved,
    bool isDeleted = false,
    String? actionFailure,
  }) => MenuListState(
    status: status ?? this.status,
    rows: rows ?? this.rows,
    isSaving: isSaving ?? this.isSaving,
    saved: saved,
    isDeleted: isDeleted,
    actionFailure: actionFailure,
  );

  @override
  List<Object?> get props => [
    status,
    rows,
    errorMessage,
    isSaving,
    saved,
    isDeleted,
    actionFailure,
  ];
}
