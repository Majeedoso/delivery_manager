import 'dart:async';

import 'package:clock/clock.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;

/// A conversation between Hanya and a person, the same page in the six apps
/// (the owner's ask, 2027-01-01): the newest message at the bottom, the older
/// ones as it is scrolled up, and a field to write. It reads again every 15
/// seconds while it is in sight, for a phone whose notifications are off.
class ConversationView extends StatefulWidget {
  /// Who writes on this side and on the other one, said on each message.
  final String me;
  final String other;

  /// What a conversation with nothing in it says.
  final String empty;

  /// A line under the field.
  final String? note;

  const ConversationView({
    super.key,
    required this.me,
    required this.other,
    required this.empty,
    this.note,
  });

  @override
  State<ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends State<ConversationView> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  late final AppLifecycleListener _lifecycle;
  Timer? _again;

  /// The words on their way, left in the field until they are sent.
  String _sent = '';

  ConversationBloc get _bloc => context.read<ConversationBloc>();

  @override
  void initState() {
    super.initState();
    _bloc.add(const LoadConversationEvent());
    _readEvery15Seconds();
    _lifecycle = AppLifecycleListener(
      onHide: () => _again?.cancel(),
      onShow: () {
        _readAgain();
        _readEvery15Seconds();
      },
    );
  }

  @override
  void dispose() {
    _again?.cancel();
    _lifecycle.dispose();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _readEvery15Seconds() {
    _again?.cancel();
    _again = Timer.periodic(const Duration(seconds: 15), (_) => _readAgain());
  }

  void _readAgain() {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      _bloc.add(const LoadConversationEvent(quiet: true));
    }
  }

  void _send() {
    _sent = _text.text.trim();
    _bloc.add(SendMessageEvent(_sent));
  }

  void _onAnswer(BuildContext context, ConversationState state) {
    if (state.failure case final failure?) {
      ErrorSnackBar.show(context, failure);
      return;
    }
    if (_text.text.trim() == _sent) _text.clear();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ConversationBloc, ConversationState>(
        listenWhen: (before, now) =>
            now.status == ConversationStatus.loaded &&
            (now.failure != null || before.isSending && !now.isSending),
        listener: _onAnswer,
        builder: (context, state) => switch (state.status) {
          ConversationStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          ConversationStatus.error => _notRead(context, state),
          ConversationStatus.loaded => SafeArea(
            child: Column(
              children: [
                Expanded(child: _messages(context, state)),
                _field(context, state),
              ],
            ),
          ),
        },
      );

  Widget _notRead(BuildContext context, ConversationState state) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ErrorMessageMapper.getUserFriendlyMessage(state.failure, l10n),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _bloc.add(const LoadConversationEvent()),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messages(BuildContext context, ConversationState state) {
    final messages = state.messages;
    if (messages.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Text(widget.empty, textAlign: TextAlign.center),
        ),
      );
    }
    return LoadMoreOnScroll(
      hasMore: state.hasMore,
      isLoadingMore: state.isLoadingOlder,
      itemCount: messages.length,
      onLoadMore: () => _bloc.add(const LoadOlderMessagesEvent()),
      child: ListView.builder(
        controller: _scroll,
        reverse: true,
        padding: const EdgeInsets.all(12),
        itemCount: messages.length + (state.isLoadingOlder ? 1 : 0),
        itemBuilder: (context, index) => index == messages.length
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            : _Bubble(
                message: messages[index],
                author: messages[index].mine ? widget.me : widget.other,
              ),
      ),
    );
  }

  Widget _field(BuildContext context, ConversationState state) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Semantics(
              identifier: 'messages.text',
              container: true,
              child: TextField(
                controller: _text,
                maxLength: 300,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.writeMessage,
                  helperText: widget.note,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            identifier: 'messages.send',
            container: true,
            child: ListenableBuilder(
              listenable: _text,
              builder: (context, _) => IconButton.filled(
                tooltip: l10n.sendMessage,
                onPressed: state.isSending || _text.text.trim().isEmpty
                    ? null
                    : _send,
                icon: const Icon(Icons.send),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A message: mine at the end of the line, the other side's at its start.
class _Bubble extends StatelessWidget {
  final Message message;
  final String author;

  const _Bubble({required this.message, required this.author});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (background, text) = message.mine
        ? (colors.secondaryContainer, colors.onSecondaryContainer)
        : (colors.surfaceContainerHighest, colors.onSurface);

    return Align(
      alignment: message.mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.body,
              textDirection: directionOf(message.body),
              style: theme.textTheme.bodyLarge?.copyWith(color: text),
            ),
            const SizedBox(height: 4),
            Text(
              '$author · ${messageTime(message.createdAt)}',
              style: theme.textTheme.bodySmall?.copyWith(color: text),
            ),
          ],
        ),
      ),
    );
  }
}

/// The direction [words] are read in, whatever the app's language: the full
/// stop of a French message would stand at its start in Arabic.
TextDirection directionOf(String words) =>
    intl.Bidi.detectRtlDirectionality(words)
    ? TextDirection.rtl
    : TextDirection.ltr;

/// When a message was written: "14:05", and its day when it is not today,
/// "31/12/2026 14:05" (without this year's).
String messageTime(DateTime at) {
  final now = clock.now();
  final day = DateUtils.isSameDay(at, now)
      ? ''
      : at.year == now.year
      ? 'dd/MM '
      : 'dd/MM/yyyy ';
  return intl.DateFormat('${day}HH:mm').format(at);
}
