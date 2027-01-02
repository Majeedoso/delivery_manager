import 'package:delivery_manager/core/utils/enums.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/utils/phone_text.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/presentation/widgets/message_labels.dart';
import 'package:delivery_manager/features/users/domain/entities/managed_user.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_bloc.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_event.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The customer a coupon is for, as the picker gives it back.
typedef PickedCustomer = ({int id, String name, String phone});

/// The one customer a coupon is for (the owner's ask, 2026-12-09): the
/// customers' accounts (the users page's bloc, filtered on customers),
/// searched by name or phone, 10 at a time as scrolled. A tap closes the
/// page with that customer.
///
/// [anyone]: the one person to write to (the owner's ask, 2027-01-01), whatever
/// app they use, or among those of one app alone, a place by its own name; the
/// page closes with that [Person].
class CustomerPickerScreen extends StatefulWidget {
  final bool anyone;

  const CustomerPickerScreen({super.key, this.anyone = false});

  @override
  State<CustomerPickerScreen> createState() => _CustomerPickerScreenState();
}

class _CustomerPickerScreenState extends State<CustomerPickerScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _customer(ManagedUser user) => ListTile(
    leading: const Icon(Icons.person_outline),
    title: Text(user.name),
    subtitle: Text(phoneText(user.phone)),
    onTap: () => Navigator.pop<PickedCustomer>(context, (
      id: user.id,
      name: user.name,
      phone: user.phone,
    )),
  );

  Widget _person(AppLocalizations l10n, ManagedUser user) {
    final person = (
      id: user.id,
      name: user.placeName ?? user.name,
      app: ManagedApp.values.byName(user.role.name),
    );
    return ListTile(
      leading: const Icon(Icons.person_outline),
      title: Text(person.name),
      subtitle: Text(
        '${personKind(l10n, person.app)} · ${phoneText(user.phone)}',
      ),
      onTap: () => Navigator.pop<Person>(context, person),
    );
  }

  /// Everyone, or those of one app alone; the words searched stay.
  Widget _apps(AppLocalizations l10n) =>
      BlocSelector<UsersBloc, UsersState, UserRole?>(
        selector: (state) => state.selectedRole,
        builder: (context, selected) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final app in <ManagedApp?>[null, ...ManagedApp.values])
                ChoiceChip(
                  label: Text(app == null ? l10n.all : accountsOf(l10n, app)),
                  selected: selected?.name == app?.name,
                  onSelected: (_) => context.read<UsersBloc>().add(
                    FilterUsersEvent(
                      role: app == null
                          ? null
                          : UserRole.values.byName(app.name),
                      status: UserStatus.active,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.anyone ? l10n.choosePerson : l10n.chooseCustomer,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: l10n.searchCustomers,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              // As the users page: asked once the typing pauses
              onChanged: (value) =>
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (!context.mounted) return;
                    if (_search.text == value) {
                      context.read<UsersBloc>().add(SearchUsersEvent(value));
                    }
                  }),
            ),
          ),
          if (widget.anyone) _apps(l10n),
          Expanded(
            child: BlocBuilder<UsersBloc, UsersState>(
              builder: (context, state) => switch (state.requestState) {
                RequestState.loading => const Center(
                  child: CircularProgressIndicator(),
                ),
                RequestState.error => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ErrorMessageMapper.getUserFriendlyMessage(
                          state.errorMessage,
                          l10n,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: () => context.read<UsersBloc>().add(
                          const LoadUsersEvent(),
                        ),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
                _ when state.users.isEmpty => Center(
                  child: Text(
                    widget.anyone ? l10n.noPersonFound : l10n.noCustomersFound,
                  ),
                ),
                _ => LoadMoreOnScroll(
                  hasMore: state.hasMorePages,
                  isLoadingMore: state.isLoadingMore,
                  itemCount: state.users.length,
                  onLoadMore: () =>
                      context.read<UsersBloc>().add(const LoadMoreUsersEvent()),
                  child: ListView.builder(
                    itemCount: state.users.length,
                    itemBuilder: (_, index) => widget.anyone
                        ? _person(l10n, state.users[index])
                        : _customer(state.users[index]),
                  ),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
