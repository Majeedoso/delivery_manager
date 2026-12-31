import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/domain/usecases/menu_usecases.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';

/// A restaurant's options, whose every change answers the whole list.
class MenuOptionsBloc extends MenuListBloc<MenuOption> {
  final int restaurantId;
  final GetMenuOptionsUseCase getOptions;
  final SaveMenuOptionUseCase saveOption;
  final DeleteMenuOptionUseCase deleteOption;
  final OrderMenuOptionsUseCase orderOptions;

  MenuOptionsBloc({
    required this.restaurantId,
    required this.getOptions,
    required this.saveOption,
    required this.deleteOption,
    required this.orderOptions,
  }) {
    on<SaveOptionEvent>(
      (event, emit) => change(
        emit,
        () => saveOption((
          restaurantId: restaurantId,
          id: event.id,
          name: event.name,
          isAvailable: null,
        )),
      ),
    );
    on<SwitchMenuRowEvent>(
      (event, emit) => change(
        emit,
        () => saveOption((
          restaurantId: restaurantId,
          id: event.id,
          name: null,
          isAvailable: event.isOn,
        )),
        meanwhile: [
          for (final option in state.rows)
            option.id == event.id ? option.withAvailable(event.isOn) : option,
        ],
      ),
    );
  }

  @override
  Future<Either<Failure, List<MenuOption>>> read() => getOptions(restaurantId);

  @override
  Future<Either<Failure, Object>> order(List<int> ids) =>
      orderOptions(MenuOrder(restaurantId: restaurantId, ids: ids));

  @override
  Future<Either<Failure, Object>> delete(int id) =>
      deleteOption((restaurantId: restaurantId, id: id));
}
