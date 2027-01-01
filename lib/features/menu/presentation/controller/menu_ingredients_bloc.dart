import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';

/// A restaurant's ingredients (the owner's ask, 2027-01-01): a list like its
/// options, at its own address. Its own type, so that `sl` and the pages tell
/// the two apart.
class MenuIngredientsBloc extends MenuOptionsBloc {
  MenuIngredientsBloc({
    required super.restaurantId,
    required super.getOptions,
    required super.saveOption,
    required super.deleteOption,
    required super.orderOptions,
  });
}
