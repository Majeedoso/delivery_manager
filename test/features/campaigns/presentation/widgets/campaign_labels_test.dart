import 'package:delivery_manager/features/campaigns/presentation/widgets/campaign_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A code's kind and status, as its line on the campaign's page and its own
/// page say them.
void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  test('a code\'s kind is what the coupon form calls it', () {
    expect(codeKind(en, 'subtotal'), en.orderSubtotal);
    expect(codeKind(en, 'delivery_fee'), en.deliveryFee);
    expect(codeKind(en, 'final_total'), en.finalTotalGlobal);
  });

  test('a code\'s status is said in the manager\'s language, an unknown one '
      'as it came', () {
    expect(codeStatus(en, 'active'), en.active);
    expect(codeStatus(en, 'draft'), en.draft);
    expect(codeStatus(en, 'disabled'), en.disabled);
    expect(codeStatus(en, 'expired'), 'expired');
  });
}
