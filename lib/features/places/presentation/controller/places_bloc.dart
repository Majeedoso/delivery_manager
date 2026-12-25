import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/domain/usecases/places_usecases.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_event.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The restaurants and stores the manager hides from customers or shows again
/// (the owner's ask, 2026-12-25).
class PlacesBloc extends Bloc<PlacesEvent, PlacesState> {
  final GetPlacesUseCase getPlaces;
  final SetPlaceVisibilityUseCase setVisibility;

  PlacesBloc({required this.getPlaces, required this.setVisibility})
    : super(const PlacesState()) {
    on<LoadPlacesEvent>(_onLoad);
    on<SetPlaceVisibilityEvent>(_onSet);
    on<ClearPlacesFailureEvent>(
      (event, emit) => emit(state.copyWith(clearActionFailure: true)),
    );
  }

  Future<void> _onLoad(LoadPlacesEvent event, Emitter<PlacesState> emit) async {
    final search = event.search ?? state.search;
    final first = event.page == 1;
    emit(
      first
          ? state.copyWith(
              status: PlacesStatus.loading,
              search: search,
              clearErrorMessage: true,
            )
          : state.copyWith(isLoadingMore: true),
    );

    final result = await getPlaces(
      PlacesQuery(page: event.page, search: search),
    );
    // A search typed meanwhile asked for its own page: this one is stale
    if (search != state.search) return;

    result.fold(
      (failure) => emit(
        first
            ? state.copyWith(
                status: PlacesStatus.error,
                errorMessage: failure.message,
              )
            : state.copyWith(
                isLoadingMore: false,
                actionFailure: failure.message,
              ),
      ),
      (page) => emit(
        state.copyWith(
          status: PlacesStatus.loaded,
          items: first ? page.items : [...state.items, ...page.items],
          currentPage: page.currentPage,
          lastPage: page.lastPage,
          isLoadingMore: false,
        ),
      ),
    );
  }

  /// The place stays where it is in the list: moving it under the finger
  /// would lose the manager's place.
  Future<void> _onSet(
    SetPlaceVisibilityEvent event,
    Emitter<PlacesState> emit,
  ) async {
    if (state.busyId != null) return;
    emit(state.copyWith(busyId: event.id, clearActionFailure: true));

    final result = await setVisibility(
      PlaceVisibilityChange(
        id: event.id,
        hidden: event.hidden,
        tellOwner: event.tellOwner,
        message: event.message,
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
