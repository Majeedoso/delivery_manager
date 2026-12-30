import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_page.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The page of a form of the menu, a category's, a dish's or a product's: its
/// fields, then what can be done with them. Leaving it with something not
/// saved asks first, and nothing can be touched while it is sent.
class MenuForm extends StatefulWidget {
  final String title;
  final bool hasChanges;
  final bool isSaving;
  final List<Widget> fields;

  /// Called once every field is filled in right.
  final VoidCallback onSave;

  /// Saves too, to start the next one on this same page; null when it is not
  /// offered.
  final VoidCallback? onSaveAndAddAnother;

  /// Which one this is, from 0: the next one gets fields nobody touched yet,
  /// from the top of the page.
  final int round;

  /// Null for a new one.
  final MenuDeletion? deletion;

  const MenuForm({
    super.key,
    required this.title,
    required this.hasChanges,
    required this.isSaving,
    required this.fields,
    required this.onSave,
    this.onSaveAndAddAnother,
    this.round = 0,
    this.deletion,
  });

  @override
  State<MenuForm> createState() => _MenuFormState();
}

class _MenuFormState extends State<MenuForm> {
  /// Another one for each round: the form itself remembers that the last one
  /// was typed in, and would call the empty fields wrong at once.
  var _formKey = GlobalKey<FormState>();

  @override
  void didUpdateWidget(MenuForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.round != oldWidget.round) _formKey = GlobalKey<FormState>();
  }

  /// A field filled in wrong is brought into sight: the form is longer than
  /// the phone.
  void _submit(VoidCallback save) {
    final wrong = _formKey.currentState!.validateGranularly();
    if (wrong.isEmpty) {
      FocusScope.of(context).unfocus();
      save();
    } else {
      Scrollable.ensureVisible(
        wrong.first.context,
        alignment: 0.2,
        duration: const Duration(milliseconds: 300),
      );
    }
  }

  Future<void> _askBeforeLeaving() async {
    final discard = await UnsavedChangesDialog.show(
      context,
      onSave: () => _submit(widget.onSave),
    );
    if (mounted && discard == true) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askBeforeLeaving();
      },
      child: Scaffold(
        appBar: menuAppBar(context, widget.title),
        body: Stack(
          children: [
            Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...widget.fields,
                    const SizedBox(height: 24),
                    ..._buttons(context),
                  ],
                ),
              ),
            ),
            if (widget.isSaving)
              Positioned.fill(
                child: MaterialTheme.getFullPageLoadingOverlay(context),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buttons(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      ElevatedButton(
        onPressed: () => _submit(widget.onSave),
        style: MaterialTheme.getPrimaryButtonStyle(context),
        child: Text(l10n.save),
      ),
      if (widget.onSaveAndAddAnother case final onSaveAndAddAnother?) ...[
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _submit(onSaveAndAddAnother),
          child: Text(l10n.saveAndAddAnother, textAlign: TextAlign.center),
        ),
      ],
      if (widget.deletion case final deletion?) ...[
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => deletion.ask(context),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          icon: const Icon(Icons.delete_outline),
          label: Text(deletion.title),
        ),
      ],
    ];
  }
}

/// Deletes something of the menu, once the manager confirms it.
class MenuDeletion {
  final String title;
  final String question;
  final VoidCallback onConfirmed;

  const MenuDeletion({
    required this.title,
    required this.question,
    required this.onConfirmed,
  });

  Future<void> ask(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(question),
        actions: [
          EqualButtonRow(
            children: [
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.delete),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ],
      ),
    );
    if (isConfirmed == true) onConfirmed();
  }
}
