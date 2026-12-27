import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Adds a category of the shops' products, edits one or deletes it: its name
/// in the three languages and, once there are two kinds of shops, those that
/// see it first. It closes with true once the list has changed.
class StoreCategoryScreen extends StatefulWidget {
  /// The category to edit; null for a new one.
  final StoreCategory? category;

  /// The kinds of shops.
  final List<Kind> kinds;

  const StoreCategoryScreen({super.key, this.category, this.kinds = const []});

  @override
  State<StoreCategoryScreen> createState() => _StoreCategoryScreenState();
}

class _StoreCategoryScreenState extends State<StoreCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _names = {
    for (final language in const ['ar', 'fr', 'en'])
      language: TextEditingController(text: widget.category?.nameIn(language)),
  };
  late final _kindIds = {...?widget.category?.kindIds};

  bool get _hasChanges =>
      !setEquals(_kindIds, {...?widget.category?.kindIds}) ||
      _names.entries.any(
        (name) =>
            name.value.text.trim() != (widget.category?.nameIn(name.key) ?? ''),
      );

  @override
  void initState() {
    super.initState();
    // Leaving asks first as soon as something is typed
    for (final name in _names.values) {
      name.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final name in _names.values) {
      name.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<StoreCategoriesBloc>().add(
      SaveStoreCategoryEvent(
        StoreCategoryDraft(
          id: widget.category?.id,
          nameAr: _names['ar']!.text.trim(),
          nameFr: _names['fr']!.text.trim(),
          nameEn: _names['en']!.text.trim(),
          kindIds: _kindIds.toList()..sort(),
        ),
      ),
    );
  }

  Future<void> _delete(StoreCategory category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          title: Text(l10n.deleteCategory),
          content: Text(
            l10n.deleteCategoryQuestion(
              category.nameIn(Localizations.localeOf(context).languageCode),
            ),
          ),
          actions: [
            EqualButtonRow(
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(l10n.delete),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ],
        );
      },
    );
    if (mounted && confirmed == true) {
      context.read<StoreCategoriesBloc>().add(
        DeleteStoreCategoryEvent(category.id),
      );
    }
  }

  Future<void> _askBeforeLeaving() async {
    final discard = await UnsavedChangesDialog.show(context, onSave: _save);
    if (mounted && discard == true) Navigator.of(context).pop();
  }

  void _onState(BuildContext context, StoreCategoriesState state) {
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
    }
    if (state.saved) {
      final l10n = AppLocalizations.of(context)!;
      final id = widget.category?.id;
      final isDeleted =
          id != null && state.categories.every((category) => category.id != id);
      ErrorSnackBar.showConfirmation(
        context,
        isDeleted ? l10n.categoryDeleted : l10n.categorySaved,
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askBeforeLeaving();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.category == null ? l10n.addCategory : l10n.editCategory,
          ),
          backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: BlocConsumer<StoreCategoriesBloc, StoreCategoriesState>(
          listener: _onState,
          builder: (context, state) => Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(key: _formKey, child: _fields(l10n)),
              ),
              if (state.isSaving)
                Positioned.fill(
                  child: MaterialTheme.getFullPageLoadingOverlay(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fields(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (language, label) in [
          ('ar', l10n.nameInArabic),
          ('fr', l10n.nameInFrench),
          ('en', l10n.nameInEnglish),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextFormField(
              key: ValueKey('storeCategory.name.$language'),
              controller: _names[language],
              maxLength: 30,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
              ),
              validator: (typed) => (typed ?? '').trim().isEmpty
                  ? l10n.kindNameRequired
                  : null,
            ),
          ),
        if (widget.kinds.length > 1) ...[
          const SizedBox(height: 8),
          Text(l10n.whichStoresFirst, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kind in widget.kinds)
                FilterChip(
                  label: Text(kind.nameIn(language)),
                  selected: _kindIds.contains(kind.id),
                  onSelected: (isChosen) => setState(
                    () => isChosen
                        ? _kindIds.add(kind.id)
                        : _kindIds.remove(kind.id),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(l10n.whichStoresFirstHint, style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _save,
          style: MaterialTheme.getPrimaryButtonStyle(context),
          child: Text(l10n.save),
        ),
        if (widget.category case final category?) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => _delete(category),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.deleteCategory),
          ),
        ],
      ],
    );
  }
}
