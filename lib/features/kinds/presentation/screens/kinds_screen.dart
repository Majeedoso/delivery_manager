import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_event.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_state.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The kinds of places on the customer's home (the owner's ask, 2026-12-24):
/// their pictures in the home's order, dragged to another place by their
/// handle, shown or hidden by their switch. A tap on one, or on +, opens its
/// form, which closes with the list saved.
class KindsScreen extends StatefulWidget {
  const KindsScreen({super.key});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<KindsScreen> createState() => _KindsScreenState();
}

class _KindsScreenState extends State<KindsScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context.read<KindsBloc>().add(const LoadKindsEvent());

  Future<void> _openForm([Kind? kind]) async {
    final saved = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.kind, arguments: kind);
    if (mounted && saved is List<Kind>) {
      context.read<KindsBloc>().add(KindsSavedEvent(saved));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.kinds),
        backgroundColor: isDark ? Colors.black : KindsScreen._orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: Semantics(
        identifier: 'kinds.new',
        container: true,
        child: FloatingActionButton(
          onPressed: _openForm,
          backgroundColor: KindsScreen._orange,
          tooltip: l10n.addKind,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      body: BlocConsumer<KindsBloc, KindsState>(
        listenWhen: (previous, current) =>
            current.actionFailure != null &&
            previous.actionFailure != current.actionFailure,
        listener: (context, state) =>
            ErrorSnackBar.show(context, state.actionFailure),
        builder: (context, state) => switch (state.status) {
          KindsStatus.loading => const Center(
            child: CircularProgressIndicator(color: KindsScreen._orange),
          ),
          KindsStatus.error => OrdersFailure(
            message: state.errorMessage ?? '',
            onRetry: _load,
          ),
          KindsStatus.loaded => _list(l10n, state),
        },
      ),
    );
  }

  Widget _list(AppLocalizations l10n, KindsState state) {
    return RefreshIndicator(
      color: KindsScreen._orange,
      onRefresh: () async => _load(),
      child: ReorderableListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        // The last card stays clear of the + button
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        buildDefaultDragHandles: false,
        onReorderItem: (from, to) {
          if (from != to) context.read<KindsBloc>().add(MoveKindEvent(from, to));
        },
        header: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            l10n.kindsHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        itemCount: state.kinds.length,
        itemBuilder: (context, index) {
          final kind = state.kinds[index];
          return _KindCard(
            key: ValueKey(kind.id),
            kind: kind,
            index: index,
            isSaving: state.isSaving,
            onTap: () => _openForm(kind),
          );
        },
      ),
    );
  }
}

class _KindCard extends StatelessWidget {
  final Kind kind;
  final int index;
  final bool isSaving;
  final VoidCallback onTap;

  const _KindCard({
    super.key,
    required this.kind,
    required this.index,
    required this.isSaving,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = kind.nameIn(Localizations.localeOf(context).languageCode);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isSaving ? null : onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 12, 8, 12),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                enabled: !isSaving,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.drag_handle),
                ),
              ),
              ProductPhoto(url: kind.imageUrl, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.placesCount(kind.placesCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                identifier: 'kinds.switch.${kind.id}',
                container: true,
                label: name,
                child: Switch(
                  value: kind.isActive,
                  onChanged: isSaving
                      ? null
                      : (isActive) => context.read<KindsBloc>().add(
                          SaveKindEvent(
                            KindDraft(id: kind.id, isActive: isActive),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
