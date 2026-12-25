import 'dart:io';

import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo_field.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_event.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Adds a kind of place to the customer's home, or edits one: a picture, a
/// name in the three languages and, for a new one, what its places work like.
/// A new one stays hidden until it is switched on in the list, or customers
/// would see it empty. It closes with every kind, as the server answered.
class KindScreen extends StatefulWidget {
  /// The kind to edit; null for a new one.
  final Kind? kind;

  const KindScreen({super.key, this.kind});

  @override
  State<KindScreen> createState() => _KindScreenState();
}

class _KindScreenState extends State<KindScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _names = {
    for (final language in const ['ar', 'fr', 'en'])
      language: TextEditingController(text: widget.kind?.nameIn(language)),
  };
  bool _isStore = false;
  File? _picture;

  bool get _hasChanges =>
      _picture != null ||
      _isStore ||
      _names.entries.any(
        (name) =>
            name.value.text.trim() != (widget.kind?.nameIn(name.key) ?? ''),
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
    final isNew = widget.kind == null;
    context.read<KindsBloc>().add(
      SaveKindEvent(
        KindDraft(
          id: widget.kind?.id,
          nameAr: _names['ar']!.text.trim(),
          nameFr: _names['fr']!.text.trim(),
          nameEn: _names['en']!.text.trim(),
          isStore: isNew ? _isStore : null,
          isActive: isNew ? false : null,
          picture: _picture,
        ),
      ),
    );
  }

  Future<void> _askBeforeLeaving() async {
    final discard = await UnsavedChangesDialog.show(context, onSave: _save);
    if (mounted && discard == true) Navigator.of(context).pop();
  }

  void _onState(BuildContext context, KindsState state) {
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
    }
    if (state.saved) {
      ErrorSnackBar.showConfirmation(
        context,
        AppLocalizations.of(context)!.kindSaved,
      );
      Navigator.of(context).pop(state.kinds);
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
          title: Text(widget.kind == null ? l10n.addKind : l10n.editKind),
          backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: BlocConsumer<KindsBloc, KindsState>(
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
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductPhotoField.ofKind(
          photo: _picture,
          url: widget.kind?.imageUrl,
          onChanged: (picture) => setState(() => _picture = picture),
        ),
        const SizedBox(height: 16),
        for (final (language, label) in [
          ('ar', l10n.nameInArabic),
          ('fr', l10n.nameInFrench),
          ('en', l10n.nameInEnglish),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextFormField(
              key: ValueKey('kind.name.$language'),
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
        if (widget.kind == null) ...[
          const SizedBox(height: 8),
          Text(l10n.kindWorksLike, style: text.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.restaurant)),
              ButtonSegment(value: true, label: Text(l10n.store)),
            ],
            selected: {_isStore},
            onSelectionChanged: (chosen) =>
                setState(() => _isStore = chosen.single),
          ),
          const SizedBox(height: 8),
          Text(l10n.kindWorksLikeHint, style: text.bodySmall),
          const SizedBox(height: 16),
          Text(l10n.newKindHint, style: text.bodySmall),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _save,
          style: MaterialTheme.getPrimaryButtonStyle(context),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
