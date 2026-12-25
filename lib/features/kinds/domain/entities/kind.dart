import 'dart:io';

import 'package:equatable/equatable.dart';

/// A kind of place on the customer's home: a picture, a name in the three
/// languages, and what its places work like, a restaurant or a store.
class Kind extends Equatable {
  final int id;
  final String nameAr;
  final String nameFr;
  final String nameEn;

  /// Its places work like a store (products), not like a restaurant (dishes).
  final bool isStore;

  /// Its own picture, or the server's for what it works like.
  final String imageUrl;

  /// Shown on the customer's home.
  final bool isActive;

  /// The places of this kind a customer can find.
  final int placesCount;

  const Kind({
    required this.id,
    required this.nameAr,
    required this.nameFr,
    required this.nameEn,
    required this.isStore,
    required this.imageUrl,
    required this.isActive,
    required this.placesCount,
  });

  String nameIn(String languageCode) => switch (languageCode) {
    'ar' => nameAr,
    'fr' => nameFr,
    _ => nameEn,
  };

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameFr,
    nameEn,
    isStore,
    imageUrl,
    isActive,
    placesCount,
  ];
}

/// A kind to add (no [id]: its names and what it works like are given), or
/// what changes in one: null is left as it is.
class KindDraft extends Equatable {
  final int? id;
  final String? nameAr;
  final String? nameFr;
  final String? nameEn;

  /// For a new one only: changed later, it would turn dishes into products.
  final bool? isStore;
  final bool? isActive;

  /// A picture just taken or picked.
  final File? picture;

  const KindDraft({
    this.id,
    this.nameAr,
    this.nameFr,
    this.nameEn,
    this.isStore,
    this.isActive,
    this.picture,
  });

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameFr,
    nameEn,
    isStore,
    isActive,
    picture?.path,
  ];
}

/// The kind given to a restaurant or a shop, on its account's card.
class PlaceKind extends Equatable {
  final int restaurantId;
  final int kindId;

  const PlaceKind({required this.restaurantId, required this.kindId});

  @override
  List<Object?> get props => [restaurantId, kindId];
}
