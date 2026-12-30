import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:equatable/equatable.dart';

enum StoreCategoriesStatus { loading, loaded, error }

class StoreCategoriesState extends Equatable {
  final StoreCategoriesStatus status;

  /// In the manager's order.
  final List<StoreCategory> categories;

  /// The kinds of shops, the hidden ones too. With a single one there is
  /// nothing to choose, and no page speaks of them.
  final List<Kind> kinds;

  /// Why the list could not be read.
  final String? errorMessage;

  /// A change is on its way: nothing else changes until it is answered.
  final bool isSaving;

  /// The form's category was just saved or deleted: it closes.
  final bool saved;

  /// Why a change was refused: the page stays, and says it once.
  final String? actionFailure;

  const StoreCategoriesState({
    this.status = StoreCategoriesStatus.loading,
    this.categories = const [],
    this.kinds = const [],
    this.errorMessage,
    this.isSaving = false,
    this.saved = false,
    this.actionFailure,
  });

  /// The kinds that categories name: one that none does would show only what
  /// all shops use.
  List<Kind> get usedKinds => [
    for (final kind in kinds)
      if (categories.any((category) => category.kindIds.contains(kind.id)))
        kind,
  ];

  /// A copy with these changes; what is said once is not kept.
  StoreCategoriesState copyWith({
    StoreCategoriesStatus? status,
    List<StoreCategory>? categories,
    List<Kind>? kinds,
    bool? isSaving,
    bool saved = false,
    String? actionFailure,
  }) => StoreCategoriesState(
    status: status ?? this.status,
    categories: categories ?? this.categories,
    kinds: kinds ?? this.kinds,
    isSaving: isSaving ?? this.isSaving,
    saved: saved,
    actionFailure: actionFailure,
  );

  @override
  List<Object?> get props => [
    status,
    categories,
    kinds,
    errorMessage,
    isSaving,
    saved,
    actionFailure,
  ];
}
