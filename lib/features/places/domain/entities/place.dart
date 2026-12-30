import 'package:equatable/equatable.dart';

/// A restaurant or a store the manager may hide from customers (the owner's
/// ask, 2026-12-25): hidden, customers neither find it nor order from it; its
/// own app, its drivers and the operators work as before.
class Place extends Equatable {
  /// The restaurant's own id.
  final int id;
  final String name;
  final bool isStore;
  final bool isHidden;

  /// Its kind on the customer's home: a store's products open on its
  /// categories.
  final int? kindId;

  const Place({
    required this.id,
    required this.name,
    this.isStore = false,
    this.isHidden = false,
    this.kindId,
  });

  @override
  List<Object?> get props => [id, name, isStore, isHidden, kindId];
}

/// A page of the places, the hidden ones first, then by name.
class PlacesPage extends Equatable {
  final List<Place> items;
  final int currentPage;
  final int lastPage;

  const PlacesPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });

  @override
  List<Object?> get props => [items, currentPage, lastPage];
}

/// Which page, and the name searched ('' for all).
class PlacesQuery extends Equatable {
  final int page;
  final String search;

  const PlacesQuery({this.page = 1, this.search = ''});

  @override
  List<Object?> get props => [page, search];
}

/// What the manager writes to a place's owner.
typedef OwnerMessage = ({int id, String message});

/// A place hidden or shown again, and whether its owner is told, with the
/// manager's own words ([message], '' for none).
class PlaceVisibilityChange extends Equatable {
  final int id;
  final bool hidden;
  final bool tellOwner;
  final String message;

  const PlaceVisibilityChange({
    required this.id,
    required this.hidden,
    this.tellOwner = false,
    this.message = '',
  });

  @override
  List<Object?> get props => [id, hidden, tellOwner, message];
}
