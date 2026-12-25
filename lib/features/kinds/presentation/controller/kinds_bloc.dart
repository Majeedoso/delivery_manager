import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/domain/usecases/kinds_usecases.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_event.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The kinds of places on the customer's home (the owner's ask, 2026-12-24):
/// read whole, shown or hidden, moved, and one added or edited by the form.
/// Each page holds its own bloc.
class KindsBloc extends Bloc<KindsEvent, KindsState> {
  final GetKindsUseCase getKinds;
  final SaveKindUseCase saveKind;
  final OrderKindsUseCase orderKinds;

  KindsBloc({
    required this.getKinds,
    required this.saveKind,
    required this.orderKinds,
  }) : super(const KindsState()) {
    on<LoadKindsEvent>(_onLoad);
    on<SaveKindEvent>(_onSave);
    on<MoveKindEvent>(_onMove);
    on<KindsSavedEvent>((event, emit) => emit(_listOf(event.kinds)));
  }

  static KindsState _listOf(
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

  Future<void> _onLoad(LoadKindsEvent event, Emitter<KindsState> emit) async {
    if (state.isSaving) return;
    emit(const KindsState());

    final result = await getKinds(const NoParameters());
    emit(
      result.fold(
        (failure) => KindsState(
          status: KindsStatus.error,
          errorMessage: failure.message,
        ),
        _listOf,
      ),
    );
  }

  Future<void> _onSave(SaveKindEvent event, Emitter<KindsState> emit) async {
    if (state.isSaving) return;
    final before = state.kinds;
    emit(_listOf(before, isSaving: true));

    final result = await saveKind(event.draft);
    emit(
      result.fold(
        (failure) => _listOf(before, actionFailure: failure.message),
        (kinds) => _listOf(kinds, saved: true),
      ),
    );
  }

  /// In its new place at once, and back in the old one if the server refuses.
  Future<void> _onMove(MoveKindEvent event, Emitter<KindsState> emit) async {
    if (state.isSaving) return;
    final before = state.kinds;
    final moved = [...before];
    moved.insert(event.to, moved.removeAt(event.from));
    emit(_listOf(moved, isSaving: true));

    final result = await orderKinds([for (final kind in moved) kind.id]);
    emit(
      result.fold(
        (failure) => _listOf(before, actionFailure: failure.message),
        _listOf,
      ),
    );
  }
}
