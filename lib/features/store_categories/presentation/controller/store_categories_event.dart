import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:equatable/equatable.dart';

abstract class StoreCategoriesEvent extends Equatable {
  const StoreCategoriesEvent();

  @override
  List<Object?> get props => [];
}

/// Reads every category, and the kinds of shops: on opening, a pull, a retry,
/// a return from a page that may have changed them.
class LoadStoreCategoriesEvent extends StoreCategoriesEvent {
  const LoadStoreCategoriesEvent();
}

/// Adds a category or edits one: the form's Save.
class SaveStoreCategoryEvent extends StoreCategoriesEvent {
  final StoreCategoryDraft draft;

  const SaveStoreCategoryEvent(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// A category dragged from one place of the list to another.
class MoveStoreCategoryEvent extends StoreCategoriesEvent {
  final int from;
  final int to;

  const MoveStoreCategoryEvent(this.from, this.to);

  @override
  List<Object?> get props => [from, to];
}

/// Deletes a category: the form's Delete, confirmed.
class DeleteStoreCategoryEvent extends StoreCategoriesEvent {
  final int id;

  const DeleteStoreCategoryEvent(this.id);

  @override
  List<Object?> get props => [id];
}
