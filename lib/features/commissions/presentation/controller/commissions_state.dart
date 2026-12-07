import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:equatable/equatable.dart';

enum CommissionsStatus { loading, loaded, error }

class CommissionsState extends Equatable {
  final CommissionsStatus status;

  /// The restaurants or drivers, by name.
  final List<Commission> items;

  /// The rate of one without their own; null until a page is read.
  final double? globalPercentage;

  /// The name searched; '' for everyone.
  final String search;

  final int currentPage;
  final int lastPage;
  final bool isLoadingMore;

  /// Why the list could not be read.
  final String? errorMessage;

  /// The one whose rate is being sent.
  final int? busyId;

  /// Why a next page or a rate failed: the list stays, and the page says it
  /// once.
  final String? actionFailure;

  const CommissionsState({
    this.status = CommissionsStatus.loading,
    this.items = const [],
    this.globalPercentage,
    this.search = '',
    this.currentPage = 1,
    this.lastPage = 1,
    this.isLoadingMore = false,
    this.errorMessage,
    this.busyId,
    this.actionFailure,
  });

  bool get hasMore => currentPage < lastPage;

  CommissionsState copyWith({
    CommissionsStatus? status,
    List<Commission>? items,
    double? globalPercentage,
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
  }) => CommissionsState(
    status: status ?? this.status,
    items: items ?? this.items,
    globalPercentage: globalPercentage ?? this.globalPercentage,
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
    globalPercentage,
    search,
    currentPage,
    lastPage,
    isLoadingMore,
    errorMessage,
    busyId,
    actionFailure,
  ];
}
