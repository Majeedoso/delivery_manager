import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/features/auth/domain/repository/base_token_repository.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_scan_repository.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/scan_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// On the start page without internet: opens Scan mode, for someone signed in
/// on a phone that holds the catalog; nothing for the others. The server
/// checks the session when the checks are sent.
class ScanOfflineButton extends StatefulWidget {
  const ScanOfflineButton({super.key});

  @override
  State<ScanOfflineButton> createState() => _ScanOfflineButtonState();
}

class _ScanOfflineButtonState extends State<ScanOfflineButton> {
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    if (ScanScreen.isOffered) _ask();
  }

  Future<void> _ask() async {
    try {
      final token = await sl<BaseTokenRepository>().getToken();
      if ((token.toOption().toNullable() ?? '').isEmpty) return;
      final desk = await sl<BaseCatalogScanRepository>().open();
      if (mounted) setState(() => _isReady = desk.lastSync != null);
    } catch (_) {
      // Its storage cannot be read: nothing to scan with
    }
  }

  @override
  Widget build(BuildContext context) => !_isReady
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 16),
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.scan),
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(
              AppLocalizations.of(context)!.scanWithoutInternet,
              textAlign: TextAlign.center,
            ),
          ),
        );
}
