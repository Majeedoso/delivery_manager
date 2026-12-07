import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/domain/usecases/commissions_usecases.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_event.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Each restaurant's or each driver's commission (the owner's ask,
/// 2026-12-06): a rate agreed with them instead of the global one, 0 for
/// none. One page shows one party; its events say which.
class CommissionsBloc extends Bloc<CommissionsEvent, CommissionsState> {
  final GetCommissionsUseCase getCommissions;
  final SetCommissionUseCase setCommission;

  CommissionsBloc({required this.getCommissions, required this.setCommission})
    : super(const CommissionsState()) {
    on<LoadCommissionsEvent>(_onLoad);
    on<SetCommissionEvent>(_onSet);
    on<ClearCommissionFailureEvent>(
      (event, emit) => emit(state.copyWith(clearActionFailure: true)),
    );
  }

  Future<void> _onLoad(
    LoadCommissionsEvent event,
    Emitter<CommissionsState> emit,
  ) async {
    final search = event.search ?? state.search;
    final first = event.page == 1;
    emit(
      first
          ? state.copyWith(
              status: CommissionsStatus.loading,
              search: search,
              clearErrorMessage: true,
            )
          : state.copyWith(isLoadingMore: true),
    );

    final result = await getCommissions(
      CommissionsQuery(party: event.party, page: event.page, search: search),
    );
    // A search typed meanwhile asked for its own page: this one is stale
    if (search != state.search) return;

    result.fold(
      (failure) => emit(
        first
            ? state.copyWith(
                status: CommissionsStatus.error,
                errorMessage: failure.message,
              )
            : state.copyWith(
                isLoadingMore: false,
                actionFailure: failure.message,
              ),
      ),
      (page) => emit(
        state.copyWith(
          status: CommissionsStatus.loaded,
          items: first ? page.items : [...state.items, ...page.items],
          globalPercentage: page.globalPercentage,
          currentPage: page.currentPage,
          lastPage: page.lastPage,
          isLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onSet(
    SetCommissionEvent event,
    Emitter<CommissionsState> emit,
  ) async {
    if (state.busyId != null) return;
    emit(state.copyWith(busyId: event.id, clearActionFailure: true));

    final result = await setCommission(
      CommissionChange(
        party: event.party,
        id: event.id,
        percentage: event.percentage,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(clearBusyId: true, actionFailure: failure.message),
      ),
      (changed) => emit(
        state.copyWith(
          clearBusyId: true,
          items: [
            for (final other in state.items)
              other.id == changed.id ? changed : other,
          ],
        ),
      ),
    );
  }
}
