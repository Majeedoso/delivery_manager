import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/places/domain/usecases/places_usecases.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Tells a place's owner that their menu was changed: one notification, only
/// when the manager asks, in their own words (the owner's choice,
/// 2026-12-30).
class TellOwnerButton extends StatelessWidget {
  final int placeId;

  const TellOwnerButton({super.key, required this.placeId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      identifier: 'menu.tellOwner',
      container: true,
      child: IconButton(
        tooltip: l10n.tellPlaceOwner,
        icon: const Icon(Icons.notifications_active_outlined),
        onPressed: () async {
          final isTold = await showDialog<bool>(
            context: context,
            builder: (_) => _TellOwnerDialog(placeId: placeId),
          );
          if (context.mounted && isTold == true) {
            ErrorSnackBar.showConfirmation(context, l10n.ownerTold);
          }
        },
      ),
    );
  }
}

/// Closes with true once the message is sent. Refused, the words stay.
class _TellOwnerDialog extends StatefulWidget {
  final int placeId;

  const _TellOwnerDialog({required this.placeId});

  @override
  State<_TellOwnerDialog> createState() => _TellOwnerDialogState();
}

class _TellOwnerDialogState extends State<_TellOwnerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  bool _isSending = false;
  String? _failure;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSending = true;
      _failure = null;
    });
    final result = await sl<TellPlaceOwnerUseCase>()((
      id: widget.placeId,
      message: _message.text.trim(),
    ));
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _isSending = false;
        _failure = ErrorMessageMapper.getUserFriendlyMessage(
          failure.message,
          AppLocalizations.of(context)!,
        );
      }),
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: !_isSending,
      child: AlertDialog(
        title: Text(l10n.tellPlaceOwner),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.tellPlaceOwnerHint),
              const SizedBox(height: 16),
              Semantics(
                identifier: 'menu.ownerMessage',
                container: true,
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: TextFormField(
                    controller: _message,
                    enabled: !_isSending,
                    maxLength: 500,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: l10n.ownerMessage,
                      errorText: _failure,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (typed) => (typed ?? '').trim().isEmpty
                        ? l10n.ownerMessageRequired
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          EqualButtonRow(
            children: [
              ElevatedButton(
                onPressed: _isSending ? null : _send,
                child: Text(l10n.sendMessage),
              ),
              TextButton(
                onPressed: _isSending
                    ? null
                    : () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
