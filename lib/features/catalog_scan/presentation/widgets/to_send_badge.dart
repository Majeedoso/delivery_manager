import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/widgets/read_again.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// [child] with the number of checks the server does not have yet, as it goes
/// down while they are sent.
class ToSendBadge extends StatelessWidget {
  final Color? color;
  final Color? textColor;
  final Widget child;

  const ToSendBadge({super.key, this.color, this.textColor, required this.child});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<CatalogSyncBloc, CatalogSyncState, int>(
        selector: (state) => state.outbox.unsent,
        builder: (context, count) => Badge(
          isLabelVisible: count > 0,
          backgroundColor: color,
          textColor: textColor,
          label: Text(
            count > 99 ? '99+' : '$count',
            semanticsLabel: AppLocalizations.of(context)!.checksToSend(count),
          ),
          child: child,
        ),
      );
}

/// The picture of the home's Scan button, with that number. The checks made in
/// a shop without internet go as the home opens, and on each return to it.
class ScanDoor extends StatefulWidget {
  final Widget child;

  const ScanDoor({super.key, required this.child});

  @override
  State<ScanDoor> createState() => _ScanDoorState();
}

class _ScanDoorState extends State<ScanDoor> with ReadAgain<ScanDoor> {
  final _sync = sl<CatalogSyncBloc>();

  @override
  void initState() {
    super.initState();
    whenBack();
  }

  @override
  void whenBack() => _sync.add(const SendChecksEvent());

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _sync,
    child: ToSendBadge(child: widget.child),
  );
}
