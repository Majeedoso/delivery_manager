import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:equatable/equatable.dart';

/// What changes one of a restaurant's lists: its categories, a category's
/// dishes or its options.
abstract class MenuListEvent extends Equatable {
  const MenuListEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the whole list: on opening, a pull, a retry, a return from a page
/// that may have changed it.
class LoadMenuListEvent extends MenuListEvent {
  const LoadMenuListEvent();
}

/// A row dragged from one place of the list to another.
class MoveMenuRowEvent extends MenuListEvent {
  final int from;
  final int to;

  const MoveMenuRowEvent(this.from, this.to);

  @override
  List<Object?> get props => [from, to];
}

/// Deletes a row, once confirmed.
class DeleteMenuRowEvent extends MenuListEvent {
  final int id;

  const DeleteMenuRowEvent(this.id);

  @override
  List<Object?> get props => [id];
}

/// The switch of a card: a category shown to customers or hidden, a dish or an
/// option available or not.
class SwitchMenuRowEvent extends MenuListEvent {
  final int id;
  final bool isOn;

  const SwitchMenuRowEvent(this.id, this.isOn);

  @override
  List<Object?> get props => [id, isOn];
}

/// Adds a category or changes one: its form's Save.
class SaveCategoryEvent extends MenuListEvent {
  final CategoryDraft draft;

  const SaveCategoryEvent(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// Adds a dish or changes one: its form's Save.
class SaveDishEvent extends MenuListEvent {
  final MenuItemDraft draft;

  /// All the options ticked on it; null when they did not change.
  final Map<int, OptionState>? ticks;

  const SaveDishEvent(this.draft, {this.ticks});

  @override
  List<Object?> get props => [draft, ticks];
}

/// Adds an option, or renames the one with this [id].
class SaveOptionEvent extends MenuListEvent {
  final int? id;
  final String name;

  const SaveOptionEvent({this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
