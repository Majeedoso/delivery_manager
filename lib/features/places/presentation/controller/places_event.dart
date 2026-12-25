import 'package:equatable/equatable.dart';

abstract class PlacesEvent extends Equatable {
  const PlacesEvent();

  @override
  List<Object?> get props => [];
}

/// Reads a page of the places: the first again (a new [search], a refresh)
/// or the next one as the list is scrolled. Without [search] the one on
/// screen stays.
class LoadPlacesEvent extends PlacesEvent {
  final int page;
  final String? search;

  const LoadPlacesEvent({this.page = 1, this.search});

  @override
  List<Object?> get props => [page, search];
}

/// Hides a place from customers or shows it again; its owner is told when
/// [tellOwner], with the manager's own [message].
class SetPlaceVisibilityEvent extends PlacesEvent {
  final int id;
  final bool hidden;
  final bool tellOwner;
  final String message;

  const SetPlaceVisibilityEvent({
    required this.id,
    required this.hidden,
    this.tellOwner = false,
    this.message = '',
  });

  @override
  List<Object?> get props => [id, hidden, tellOwner, message];
}

/// The page said why an action failed.
class ClearPlacesFailureEvent extends PlacesEvent {
  const ClearPlacesFailureEvent();
}
