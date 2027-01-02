import 'package:delivery_manager/core/widgets/read_again.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_page.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_event.dart';
import 'package:delivery_manager/features/messages/presentation/widgets/conversation_view.dart';
import 'package:delivery_manager/features/messages/presentation/widgets/message_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One person's conversation, which every manager shares.
class ConversationScreen extends StatefulWidget {
  final Person person;

  const ConversationScreen({super.key, required this.person});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen>
    with ReadAgain {
  @override
  void whenAnnounced() => context.read<ConversationBloc>().add(
    const LoadConversationEvent(quiet: true),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final person = widget.person;

    return Scaffold(
      // The name last: a long one ends in "…"
      appBar: menuAppBar(
        context,
        '${personKind(l10n, person.app)} · ${person.name}',
      ),
      body: ConversationView(
        me: hanya,
        other: person.name,
        empty: l10n.messagesEmpty,
        note: l10n.messageNewsOnly,
      ),
    );
  }
}
