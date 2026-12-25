import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:equatable/equatable.dart';

enum PlacesStatus { loading, loaded, error }

class PlacesState extends Equatable {
  final PlacesStatus status;

  /// The restaurants and stores, the hidden ones first.
  final List<Place> items;

  /// The name searched; '' for every place.
  final String search;

  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;

  /// Why the list could not be read.
  final String? errorMessage;

  /// The place whose change is being sent.
  final int? busyId;

  /// Why a next page or a change failed: the list stays, and the page says
  /// it once.
  final String? actionFailure;

  const PlacesState({
    this.status = PlacesStatus.loading,
    this.items = const [],
    this.search = '',
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.errorMessage,
    this.busyId,
    this.actionFailure,
  });

  bool get hasMore => currentPage < lastPage;

  PlacesState copyWith({
    PlacesStatus? status,
    List<Place>? items,
    String? search,
    int? currentPage,
    int? lastPage,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearErrorMessage = false,
    int? busyId,
    bool clearBusyId = false,
    String? actionFailure,
    bool clearActionFailure = false,
  }) => PlacesState(
    status: status ?? this.status,
    items: items ?? this.items,
    search: search ?? this.search,
    currentPage: currentPage ?? this.currentPage,
    lastPage: lastPage ?? this.lastPage,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    busyId: clearBusyId ? null : busyId ?? this.busyId,
    actionFailure: clearActionFailure
        ? null
        : actionFailure ?? this.actionFailure,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    search,
    currentPage,
    lastPage,
    isLoadingMore,
    errorMessage,
    busyId,
    actionFailure,
  ];
}
