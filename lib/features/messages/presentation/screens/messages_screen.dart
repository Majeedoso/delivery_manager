import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/core/widgets/read_again.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_page.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_event.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_state.dart';
import 'package:delivery_manager/features/messages/presentation/widgets/conversation_view.dart';
import 'package:delivery_manager/features/messages/presentation/widgets/message_labels.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The messages with the people of the other apps (the owner's ask,
/// 2027-01-01), the newest first: a line for each person, with how many of
/// their answers no manager has read, and one for each message to everyone.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> with ReadAgain {
  MessagesBloc get _bloc => context.read<MessagesBloc>();

  @override
  void whenBack() => _bloc.add(const LoadMessagesEvent(quiet: true));

  @override
  void whenAnnounced() => whenBack();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: menuAppBar(context, l10n.messages),
      floatingActionButton: Semantics(
        identifier: 'messages.new',
        container: true,
        child: FloatingActionButton.extended(
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.newMessage),
          backgroundColor: ThemeColors.brandOrange,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: Text(l10n.newMessage),
        ),
      ),
      body: BlocConsumer<MessagesBloc, MessagesState>(
        listenWhen: (_, state) =>
            state.status == MessagesStatus.loaded && state.failure != null,
        listener: (context, state) =>
            ErrorSnackBar.show(context, state.failure),
        builder: (context, state) => switch (state.status) {
          MessagesStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          MessagesStatus.error => OrdersFailure(
            message: state.failure ?? '',
            onRetry: () => _bloc.add(const LoadMessagesEvent()),
          ),
          MessagesStatus.loaded => RefreshIndicator(
            onRefresh: () async => whenBack(),
            child: _lines(l10n, state),
          ),
        },
      ),
    );
  }

  Widget _lines(AppLocalizations l10n, MessagesState state) {
    final lines = state.conversations;
    if (lines.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
        children: [Text(l10n.messagesEmpty, textAlign: TextAlign.center)],
      );
    }
    return LoadMoreOnScroll(
      hasMore: state.hasMore,
      isLoadingMore: state.isLoadingMore,
      itemCount: lines.length,
      onLoadMore: () => _bloc.add(const LoadMoreMessagesEvent()),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: lines.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) => index == lines.length
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            : _Line(lines[index]),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final Conversation conversation;

  const _Line(this.conversation);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final Conversation(:person, :app, :body, :unread) = conversation;
    final words = person != null && conversation.mine ? '$hanya: $body' : body;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        // One to everyone is whole here already
        onTap: person == null
            ? null
            : () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.conversation, arguments: person),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person == null
                          ? everyoneOf(l10n, app)
                          : '${person.name} · ${personKind(l10n, app)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      words,
                      textDirection: directionOf(words),
                      style: theme.textTheme.bodyLarge,
                      maxLines: person == null ? null : 2,
                      overflow: person == null ? null : TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      messageTime(conversation.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (unread > 0) ...[
                const SizedBox(width: 12),
                Badge(
                  label: Text(
                    unread > 99 ? '99+' : '$unread',
                    semanticsLabel: l10n.unreadMessages(unread),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
