import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/read_again.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo_field.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/shop_product_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/scan_camera.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/scan_product_card.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/to_send_badge.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/to_send_sheet.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/type_digits_dialog.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/visit_sheet.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

/// Scan mode (the owner's plan, 2027-01-02): in a shop, one product after the
/// other in front of the camera, compared with what the phone knows of it, and
/// said to be right, corrected, added or put aside. It works without internet
/// once the catalog was downloaded.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  /// Its database and its camera are made for phones.
  static bool get isOffered =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with ReadAgain<ScanScreen> {
  late final _scan = context.read<ScanBloc>();
  late final _sync = context.read<CatalogSyncBloc>();

  @override
  void initState() {
    super.initState();
    _open();
    _sync.add(const SyncCatalogEvent());
  }

  @override
  void whenBack() => _sync.add(const SyncCatalogEvent());

  void _open() => _scan.add(const OpenScanEvent());

  Future<void> _takePhoto() async {
    final photo = await takeProductPhoto(context, ImageSource.camera);
    if (mounted) _scan.add(PhotoTakenEvent(photo));
  }

  Future<void> _typeDigits() async {
    final barcode = await showDialog<String>(
      context: context,
      builder: (_) => const TypeDigitsDialog(),
    );
    if (barcode != null && mounted) _scan.add(CodeReadEvent(barcode));
  }

  Future<void> _openVisit(ScanDesk desk) async {
    final visit = await showModalBottomSheet<ShopVisit>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => VisitSheet(visit: desk.visit, summary: desk.summary),
    );
    if (visit != null && mounted) _scan.add(SaveVisitEvent(visit));
  }

  void _openToSend() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        BlocProvider.value(value: _sync, child: const ToSendSheet()),
  );

  void _openForm(ScanCard card) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: _scan,
        child: ShopProductScreen(
          product: card.found.product,
          barcode: card.isShopCode ? '' : card.barcode,
          photo: card.found.photo,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      // The lists of the form, and how much of the visit is sent
      BlocListener<CatalogSyncBloc, CatalogSyncState>(
        listenWhen: (before, now) =>
            before.lastSync != now.lastSync || before.outbox != now.outbox,
        listener: (_, _) => _open(),
      ),
      BlocListener<ScanBloc, ScanState>(
        // (a page above this one says it itself)
        listenWhen: (_, now) =>
            now.hasFailed && (ModalRoute.isCurrentOf(context) ?? true),
        listener: (context, _) => ErrorSnackBar.show(
          context,
          AppLocalizations.of(context)!.notKeptOnPhone,
        ),
      ),
      BlocListener<ScanBloc, ScanState>(
        listenWhen: (before, now) =>
            now.photoOf != null && before.photoOf != now.photoOf,
        listener: (_, _) => _takePhoto(),
      ),
    ],
    child: BlocBuilder<ScanBloc, ScanState>(builder: _page),
  );

  Widget _page(BuildContext context, ScanState state) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final desk = state.desk;
    final isReady = desk?.lastSync != null;

    return PopScope(
      // The photo is on its way
      canPop: state.photoOf == null,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.scan),
          backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            if (isReady)
              Semantics(
                identifier: 'scan.digits',
                container: true,
                child: IconButton(
                  tooltip: l10n.typeDigits,
                  icon: const Icon(Icons.dialpad),
                  onPressed: _typeDigits,
                ),
              ),
            Semantics(
              identifier: 'scan.toSend',
              container: true,
              child: IconButton(
                tooltip: l10n.toSend,
                icon: const ToSendBadge(
                  color: Colors.white,
                  textColor: ThemeColors.brandOrangeOnLight,
                  child: Icon(Icons.cloud_upload_outlined),
                ),
                onPressed: _openToSend,
              ),
            ),
          ],
        ),
        body: switch (desk) {
          null when state.hasFailed => OrdersFailure(
            message: l10n.notKeptOnPhone,
            onRetry: _open,
          ),
          null => const Center(child: CircularProgressIndicator()),
          ScanDesk(lastSync: null) => _FirstDownload(
            onDownload: () => _sync.add(const SyncCatalogEvent(isAsked: true)),
          ),
          final desk => _shelf(l10n, state, desk),
        },
      ),
    );
  }

  Widget _shelf(AppLocalizations l10n, ScanState state, ScanDesk desk) {
    final card = state.card;
    return Column(
      children: [
        _VisitLine(desk: desk, onTap: () => _openVisit(desk)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ScanCamera(
            isOn: state.photoOf == null,
            isReading: !(card?.awaitsAnswer ?? false),
            onCode: (barcode) => _scan.add(CodeReadEvent(barcode)),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: card == null
                ? _NextOne(kept: state.kept)
                : ScanProductCard(
                    key: ValueKey(card),
                    card: card,
                    categories: desk.categories,
                    categoryId: state.categoryId,
                    onConfirm: (categoryId, {required takesPhoto}) => _scan.add(
                      ConfirmProductEvent(
                        categoryId: categoryId,
                        takesPhoto: takesPhoto,
                      ),
                    ),
                    onEdit: () => _openForm(card),
                    onFinishLater: () => _scan.add(const FinishLaterEvent()),
                    onSkip: () => _scan.add(const CloseCardEvent()),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Where the person is and what was checked there, or the start of a visit.
class _VisitLine extends StatelessWidget {
  final ScanDesk desk;
  final VoidCallback onTap;

  const _VisitLine({required this.desk, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visit = desk.visit;
    return Semantics(
      identifier: 'scan.visit',
      container: true,
      child: ListTile(
        leading: const Icon(Icons.storefront_outlined),
        title: Text(
          visit == null
              ? l10n.startVisit
              : shopName(visit.place, visit.city),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: visit == null
            ? null
            : Text(l10n.productsChecked(desk.summary?.checked ?? 0)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/// Under the camera while it looks for a product: what was just kept.
class _NextOne extends StatelessWidget {
  final KeptCheck? kept;

  const _NextOne({required this.kept});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        if (kept case KeptCheck(:final label)) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: doneColor(theme)),
              const SizedBox(width: 8),
              Flexible(child: Text(label, style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Text(
          AppLocalizations.of(context)!.pointAtBarcode,
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Before the phone has the catalog: a large download, so it is asked for.
class _FirstDownload extends StatelessWidget {
  final VoidCallback onDownload;

  const _FirstDownload({required this.onDownload});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return BlocBuilder<CatalogSyncBloc, CatalogSyncState>(
      builder: (context, sync) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.cloud_download_outlined,
              size: 48,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(l10n.downloadCatalogFirst, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            if (sync.isBusy) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 12),
              Text(
                l10n.productsReceived(sync.downloaded),
                textAlign: TextAlign.center,
              ),
            ] else ...[
              if (syncProblemText(l10n, sync) case final problem?) ...[
                Text(
                  problem,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.error),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton(onPressed: onDownload, child: Text(l10n.download)),
            ],
          ],
        ),
      ),
    );
  }
}
