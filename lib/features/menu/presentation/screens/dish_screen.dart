import 'dart:io';

import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/search_dropdown.dart';
import 'package:delivery_manager/core/widgets/weight_field.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo_field.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/dishes_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/dish_ingredients_picker.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/dish_options_picker.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_form.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/whole_number_field.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/words_field.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Adds a dish to a restaurant's menu, edits one or deletes it: all its own
/// app has, and its category. "Save and add another" keeps what a menu
/// repeats from one dish to the next.
class DishScreen extends StatefulWidget {
  final int restaurantId;

  /// The category the dish is in, or is added from.
  final MenuCategory category;

  /// The dish to edit; null for a new one.
  final MenuItem? dish;

  const DishScreen({
    super.key,
    required this.restaurantId,
    required this.category,
    this.dish,
  });

  @override
  State<DishScreen> createState() => _DishScreenState();
}

class _DishScreenState extends State<DishScreen> {
  late final _name = TextEditingController(text: widget.dish?.name);
  late final _price = TextEditingController(
    text: widget.dish?.price.toString(),
  );
  late final _minutes = TextEditingController(
    text: widget.dish?.preparationMinutes.toString(),
  );
  late final _weight = TextEditingController(
    text: widget.dish?.weightGrams?.toString(),
  );
  final _searchWord = TextEditingController();
  late List<String> _searchWords = widget.dish?.searchKeywords ?? const [];
  late bool _isAvailable = widget.dish?.isAvailable ?? true;
  late int _categoryId = widget.category.id;
  File? _photo;

  /// The photo the dish has, until it is removed.
  late String? _photoUrl = widget.dish?.photoUrl;
  bool _photoRemoved = false;

  /// The options ticked: this one map all along, the open list reads it.
  late final Map<int, OptionState> _ticks = {...?widget.dish?.options};

  /// The ingredients ticked: this one set all along, the open list reads it.
  late final Set<String> _ingredients = {...?widget.dish?.ingredients};

  /// Those the dish has on the server.
  late Set<String> _savedIngredients = {..._ingredients};

  /// The dish on the server; null until a new one is saved.
  late int? _id = widget.dish?.id;

  /// What the form opened on: leaving asks first once it holds anything else.
  late MenuItemDraft _start;
  late Map<int, OptionState> _startTicks = {..._ticks};

  /// The button used was "Save and add another".
  bool _another = false;
  int _round = 0;

  List<TextEditingController> get _typed => [
    _name,
    _price,
    _minutes,
    _weight,
    _searchWord,
  ];

  /// The dish as the form has it. Its category goes only when it changes: it
  /// would put the dish last there. Its ingredients too: the name of one
  /// renamed or deleted since the dish was read would add it again.
  MenuItemDraft get _draft => MenuItemDraft(
    restaurantId: widget.restaurantId,
    id: _id,
    categoryId: _id != null && _categoryId == widget.category.id
        ? null
        : _categoryId,
    name: _name.text.trim(),
    price: int.tryParse(_price.text),
    preparationMinutes: int.tryParse(_minutes.text),
    weightGrams: int.tryParse(_weight.text) ?? MenuItemDraft.notWeighed,
    isAvailable: _isAvailable,
    ingredients: setEquals(_ingredients, _savedIngredients)
        ? null
        : _ingredients.toList(),
    searchKeywords: WordsField.withTyped(_searchWords, _searchWord),
    photo: _photo,
    withoutPhoto: _photo == null && _photoRemoved && _photoUrl != null,
  );

  @override
  void initState() {
    super.initState();
    _start = _draft;
    for (final typed in _typed) {
      typed.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final typed in _typed) {
      typed.dispose();
    }
    super.dispose();
  }

  void _save({bool another = false}) {
    _another = another;
    final isSameTicks = mapEquals(_ticks, widget.dish?.options ?? const {});
    context.read<DishesBloc>().add(
      SaveDishEvent(_draft, ticks: isSameTicks ? null : {..._ticks}),
    );
  }

  void _onState(BuildContext context, MenuListState<MenuItem> state) {
    final l10n = AppLocalizations.of(context)!;
    final saved = state.saved;
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
      if (saved != null) setState(() => _keepWithoutOptions(saved));
      return;
    }
    if (saved == null && !state.isDeleted) return;
    ErrorSnackBar.showConfirmation(
      context,
      state.isDeleted ? l10n.dishDeleted : l10n.dishSaved,
    );
    if (_another && !state.isDeleted) {
      setState(_startAnother);
    } else {
      Navigator.of(context).pop();
    }
  }

  /// The dish is saved, its options are not: saving again sends them, and
  /// adds no second dish.
  void _keepWithoutOptions(MenuItem saved) {
    _id = saved.id;
    _photo = null;
    _photoUrl = saved.photoUrl;
    _photoRemoved = false;
    _savedIngredients = {..._ingredients};
    _start = _draft;
    _startTicks = {...?widget.dish?.options};
  }

  /// An empty form for the next dish, but for its category, its time and its
  /// options.
  void _startAnother() {
    _id = null;
    for (final typed in [_name, _price, _weight, _searchWord]) {
      typed.clear();
    }
    _searchWords = const [];
    _ingredients.clear();
    _savedIngredients = const {};
    _isAvailable = true;
    _photo = null;
    _photoUrl = null;
    _photoRemoved = false;
    _start = _draft;
    _startTicks = {..._ticks};
    _round++;
  }

  /// An option deleted since the dish was read has left it already.
  void _forgetDeletedOptions(
    BuildContext context,
    MenuListState<MenuOption> state,
  ) {
    final ids = {for (final option in state.rows) option.id};
    setState(() {
      for (final ticks in [_ticks, _startTicks]) {
        ticks.removeWhere((id, _) => !ids.contains(id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dish = widget.dish;

    return BlocListener<MenuOptionsBloc, MenuListState<MenuOption>>(
      listenWhen: (_, state) => state.status == MenuListStatus.loaded,
      listener: _forgetDeletedOptions,
      child: BlocConsumer<DishesBloc, MenuListState<MenuItem>>(
        listener: _onState,
        builder: (context, state) => MenuForm(
          title: dish == null ? l10n.addDish : l10n.editDish,
          hasChanges: _draft != _start || !mapEquals(_ticks, _startTicks),
          isSaving: state.isSaving,
          round: _round,
          onSave: _save,
          onSaveAndAddAnother: dish == null
              ? () => _save(another: true)
              : null,
          deletion: dish == null
              ? null
              : MenuDeletion(
                  title: l10n.deleteDish,
                  question: l10n.deleteItemQuestion(dish.name),
                  onConfirmed: () => context.read<DishesBloc>().add(
                    DeleteMenuRowEvent(dish.id),
                  ),
                ),
          fields: _fields(l10n),
        ),
      ),
    );
  }

  List<Widget> _fields(AppLocalizations l10n) {
    const gap = SizedBox(height: 16);
    return [
      ProductPhotoField(
        photo: _photo,
        url: _photoRemoved ? null : _photoUrl,
        onChanged: (photo) => setState(() {
          _photo = photo;
          _photoRemoved = photo == null;
        }),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.itemAvailable),
        value: _isAvailable,
        onChanged: (isOn) => setState(() => _isAvailable = isOn),
      ),
      const SizedBox(height: 8),
      TextFormField(
        key: const ValueKey('dish.name'),
        controller: _name,
        autofocus: _round > 0,
        maxLength: 255,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: l10n.dishName,
          counterText: '',
          border: const OutlineInputBorder(),
        ),
        validator: (typed) =>
            (typed ?? '').trim().isEmpty ? l10n.dishNameRequired : null,
      ),
      gap,
      WordsField(
        identifier: 'dish.searchWord',
        label: l10n.searchWords,
        hint: l10n.searchWordsHint,
        addLabel: l10n.addSearchWord,
        controller: _searchWord,
        words: _searchWords,
        onChanged: (words) => setState(() => _searchWords = words),
      ),
      gap,
      BlocBuilder<MenuCategoriesBloc, MenuListState<MenuCategory>>(
        builder: (context, state) => SearchDropdown(
          identifier: 'dish.category',
          label: l10n.storeCategory,
          chosen: _categoryId,
          choices: {
            widget.category.id: widget.category.name,
            for (final category in state.rows) category.id: category.name,
          },
          onChosen: (id) => setState(() => _categoryId = id ?? _categoryId),
        ),
      ),
      gap,
      WholeNumberField(
        key: const ValueKey('dish.price'),
        controller: _price,
        label: '${l10n.orderPrice} (${l10n.currency})',
        max: 99999,
        refusal: l10n.wholePriceRequired,
      ),
      gap,
      WholeNumberField(
        key: const ValueKey('dish.minutes'),
        controller: _minutes,
        label: l10n.preparationMinutes,
        max: 300,
        refusal: l10n.preparationMinutesRequired,
      ),
      gap,
      WeightField(key: const ValueKey('dish.weight'), controller: _weight),
      gap,
      DishIngredientsPicker(
        ticked: _ingredients,
        onToggled: (name) => setState(() {
          if (!_ingredients.remove(name)) _ingredients.add(name);
        }),
      ),
      gap,
      DishOptionsPicker(
        ticks: _ticks,
        onTicked: (id, state) => setState(
          () => state == null ? _ticks.remove(id) : _ticks[id] = state,
        ),
      ),
    ];
  }
}
