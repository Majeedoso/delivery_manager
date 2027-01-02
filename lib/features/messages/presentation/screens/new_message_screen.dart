import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_page.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/features/messages/presentation/widgets/message_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// A new message: to one person, searched by name or phone, whose
/// conversation opens, or to everyone of the apps ticked (the owner's choice,
/// 2027-01-01). One to everyone rings their phones and cannot be taken back:
/// it is asked first.
class NewMessageScreen extends StatefulWidget {
  const NewMessageScreen({super.key});

  @override
  State<NewMessageScreen> createState() => _NewMessageScreenState();
}

class _NewMessageScreenState extends State<NewMessageScreen> {
  final _text = TextEditingController();
  final _apps = <ManagedApp>{};
  bool _isSending = false;

  bool get _hasWords => _text.text.trim().isNotEmpty;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _writeToOne() async {
    final navigator = Navigator.of(context);
    final person = await navigator.pushNamed<Object?>(AppRoutes.personPicker);
    if (!mounted || person is! Person) return;
    // Words already typed wait under the conversation
    _hasWords
        ? navigator.pushNamed(AppRoutes.conversation, arguments: person)
        : navigator.pushReplacementNamed(
            AppRoutes.conversation,
            arguments: person,
          );
  }

  Future<void> _sendToEveryone() async {
    final l10n = AppLocalizations.of(context)!;
    final isSure = await _ask(
      l10n.sendMessageQuestion,
      [
        for (final app in _apps) '• ${everyoneOf(l10n, app)}',
        '',
        l10n.messageCannotBeTakenBack,
      ].join('\n'),
      l10n.sendMessage,
    );
    if (!mounted || !isSure) return;

    setState(() => _isSending = true);
    final answer = await sl<SendToEveryoneUseCase>()((
      apps: _apps,
      text: _text.text.trim(),
    ));
    if (!mounted) return;
    answer.fold(
      (failure) {
        setState(() => _isSending = false);
        ErrorSnackBar.show(context, failure.message);
      },
      (_) {
        ErrorSnackBar.showConfirmation(context, l10n.messageSent);
        Navigator.of(context).pop();
      },
    );
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context)!;
    final isLeaving = await _ask(
      l10n.leaveUnsentQuestion,
      null,
      l10n.discard,
    );
    if (mounted && isLeaving) Navigator.of(context).pop();
  }

  Future<bool> _ask(String title, String? content, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: content == null ? null : Text(content),
          actions: [
            EqualButtonRow(
              children: [
                ElevatedButton(
                  style: MaterialTheme.getPrimaryButtonStyle(context),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(yes),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
              ],
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: !_hasWords,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSending) _leave();
      },
      child: Scaffold(
        appBar: menuAppBar(context, l10n.newMessage),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.messageTo,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // Else it is one control with the whole card
                  Semantics(
                    container: true,
                    child: ListTile(
                      title: Text(l10n.onePerson),
                      subtitle: Text(
                        l10n.searchCustomers,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _isSending ? null : _writeToOne,
                    ),
                  ),
                  const Divider(height: 1),
                  for (final app in ManagedApp.values)
                    CheckboxListTile(
                      title: Text(everyoneOf(l10n, app)),
                      value: _apps.contains(app),
                      onChanged: _isSending
                          ? null
                          : (isTicked) => setState(
                              () => isTicked!
                                  ? _apps.add(app)
                                  : _apps.remove(app),
                            ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              identifier: 'messages.text',
              container: true,
              child: TextField(
                controller: _text,
                enabled: !_isSending,
                maxLength: 300,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.writeMessage,
                  helperText: l10n.messageNewsOnly,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              identifier: 'messages.send',
              container: true,
              child: ElevatedButton(
                style: MaterialTheme.getPrimaryButtonStyle(context),
                onPressed: _isSending || _apps.isEmpty || !_hasWords
                    ? null
                    : _sendToEveryone,
                child: _isSending
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.sendMessage),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
