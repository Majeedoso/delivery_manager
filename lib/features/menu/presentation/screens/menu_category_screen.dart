import 'dart:io';

import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo_field.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_form.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Adds a category to a restaurant's menu, edits one or deletes it. It closes
/// with ({MenuCategory? category}): the one saved, none once it is deleted.
class MenuCategoryScreen extends StatefulWidget {
  final int restaurantId;

  /// The category to edit; null for a new one.
  final MenuCategory? category;

  const MenuCategoryScreen({
    super.key,
    required this.restaurantId,
    this.category,
  });

  @override
  State<MenuCategoryScreen> createState() => _MenuCategoryScreenState();
}

class _MenuCategoryScreenState extends State<MenuCategoryScreen> {
  late final _name = TextEditingController(text: widget.category?.name);
  late bool _isShown = widget.category?.isShown ?? true;
  File? _photo;
  bool _photoRemoved = false;

  /// The photo the category has, until it is removed.
  String? get _photoUrl => _photoRemoved ? null : widget.category?.photoUrl;

  bool get _hasChanges =>
      _name.text.trim() != (widget.category?.name ?? '') ||
      _isShown != (widget.category?.isShown ?? true) ||
      _photo != null ||
      _photoUrl != widget.category?.photoUrl;

  @override
  void initState() {
    super.initState();
    // Leaving asks first as soon as something is typed
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => context.read<MenuCategoriesBloc>().add(
    SaveCategoryEvent(
      CategoryDraft(
        restaurantId: widget.restaurantId,
        id: widget.category?.id,
        name: _name.text.trim(),
        isShown: _isShown,
        photo: _photo,
        withoutPhoto: _photo == null && _photoUrl != widget.category?.photoUrl,
      ),
    ),
  );

  void _onState(BuildContext context, MenuListState<MenuCategory> state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
    }
    if (state.saved != null || state.isDeleted) {
      ErrorSnackBar.showConfirmation(
        context,
        state.isDeleted ? l10n.categoryDeleted : l10n.categorySaved,
      );
      Navigator.of(context).pop((category: state.saved));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final category = widget.category;

    return BlocConsumer<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      listener: _onState,
      builder: (context, state) => MenuForm(
        title: category == null ? l10n.addCategory : l10n.editCategory,
        hasChanges: _hasChanges,
        isSaving: state.isSaving,
        onSave: _save,
        deletion: category == null
            ? null
            : MenuDeletion(
                title: l10n.deleteCategory,
                question: l10n.deleteCategoryQuestion(category.name),
                onConfirmed: () => context.read<MenuCategoriesBloc>().add(
                  DeleteMenuRowEvent(category.id),
                ),
              ),
        fields: [
          ProductPhotoField(
            photo: _photo,
            url: _photoUrl,
            onChanged: (photo) => setState(() {
              _photo = photo;
              _photoRemoved = photo == null;
            }),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('menuCategory.name'),
            controller: _name,
            maxLength: 255,
            decoration: InputDecoration(
              labelText: l10n.categoryName,
              counterText: '',
              border: const OutlineInputBorder(),
            ),
            validator: (typed) => (typed ?? '').trim().isEmpty
                ? l10n.categoryNameRequired
                : null,
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.categoryShown),
            value: _isShown,
            onChanged: (isOn) => setState(() => _isShown = isOn),
          ),
        ],
      ),
    );
  }
}
