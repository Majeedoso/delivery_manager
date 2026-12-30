import 'package:delivery_manager/features/places/domain/entities/place.dart';

/// A place as `/manager/places` sends it.
class PlaceModel extends Place {
  const PlaceModel({
    required super.id,
    required super.name,
    super.isStore,
    super.isHidden,
    super.kindId,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) => PlaceModel(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
    isStore: json['store_type'] == 'store',
    isHidden: json['hidden_by_manager'] == true,
    kindId: json['kind_id'] as int?,
  );
}

/// A page of places.
class PlacesPageModel extends PlacesPage {
  const PlacesPageModel({
    required super.items,
    required super.currentPage,
    required super.lastPage,
  });

  factory PlacesPageModel.fromJson(Map<String, dynamic> data) {
    final pagination = data['pagination'] as Map<String, dynamic>? ?? const {};
    return PlacesPageModel(
      items: (data['places'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(PlaceModel.fromJson)
          .toList(),
      currentPage: pagination['current_page'] as int? ?? 1,
      lastPage: pagination['last_page'] as int? ?? 1,
    );
  }
}
