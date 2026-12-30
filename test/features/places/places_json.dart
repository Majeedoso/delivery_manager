/// A place as `/manager/places` lists it.
Map<String, dynamic> placeJson({
  int id = 4,
  String name = 'Pizzeria Le Phare',
  String storeType = 'restaurant',
  int kindId = 1,
  bool hidden = false,
}) => {
  'id': id,
  'name': name,
  'store_type': storeType,
  'kind_id': kindId,
  'hidden_by_manager': hidden,
};

/// GET /manager/places: a page, the hidden ones first.
Map<String, dynamic> placesJson(
  List<Map<String, dynamic>> places, {
  int currentPage = 1,
  int lastPage = 1,
}) => {
  'success': true,
  'message': 'Places retrieved successfully',
  'data': {
    'places': places,
    'pagination': {
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': 10,
      'total': places.length,
      'has_more_pages': currentPage < lastPage,
    },
  },
};
