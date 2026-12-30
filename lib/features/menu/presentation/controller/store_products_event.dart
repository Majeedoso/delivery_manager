import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:equatable/equatable.dart';

abstract class StoreProductsEvent extends Equatable {
  const StoreProductsEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the first page of the products whose name holds [search]: on opening,
/// new words, a pull, a retry, a return from the form of a new one.
class LoadProductsEvent extends StoreProductsEvent {
  final String search;

  const LoadProductsEvent([this.search = '']);

  @override
  List<Object?> get props => [search];
}

/// Reads the next page as the list is scrolled.
class LoadMoreProductsEvent extends StoreProductsEvent {
  const LoadMoreProductsEvent();
}

/// The switch of a card: the product available or not.
class SwitchProductEvent extends StoreProductsEvent {
  final int id;
  final bool isOn;

  const SwitchProductEvent(this.id, this.isOn);

  @override
  List<Object?> get props => [id, isOn];
}

/// The form saved the product [id] as this [product], or deleted it (null).
class ProductChangedEvent extends StoreProductsEvent {
  final int id;
  final MenuItem? product;

  const ProductChangedEvent(this.id, this.product);

  @override
  List<Object?> get props => [id, product];
}
