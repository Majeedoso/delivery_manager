import 'package:delivery_manager/core/widgets/weight_field.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/locator.dart';
import '../../helpers/pump.dart';

/// The weight of a dish or a product (the owner's ask, 2026-12-31): asked for
/// while the manager limits what a driver carries, as the server does. The
/// same file in the Restaurant, Store and Manager apps.
void main() {
  final form = GlobalKey<FormState>();
  final field = find.byType(WeightField);
  final typed = TextEditingController();

  Future<void> open(
    WidgetTester tester, {
    required bool isLimited,
    Locale locale = const Locale('en'),
  }) {
    typed.clear();
    publicSettings.values['weight_limit_enabled'] = isLimited;
    return pumpPage(
      tester,
      Scaffold(
        body: Form(key: form, child: WeightField(controller: typed)),
      ),
      locale: locale,
    );
  }

  for (final (isLimited, label) in [
    (false, 'Weight in grams (optional)'),
    (true, 'Weight in grams'),
  ]) {
    testWidgets('"$label": from 1 g to 100 kg', (tester) async {
      final en = lookupAppLocalizations(const Locale('en'));
      await open(tester, isLimited: isLimited);
      expect(find.text(label), findsOneWidget);

      for (final (written, isTaken) in [
        ('', !isLimited),
        ('0', false),
        ('1', true),
        ('100000', true),
        ('100001', false),
      ]) {
        await tester.enterText(field, written);
        expect(form.currentState!.validate(), isTaken, reason: '"$written"');
        await tester.pump();
        expect(
          find.text(en.itemWeightInvalid),
          isTaken ? findsNothing : findsOneWidget,
        );
      }
    });
  }

  testWidgets('takes digits only', (tester) async {
    await open(tester, isLimited: true);
    await tester.enterText(field, '1 500 g');

    expect(typed.text, '1500');
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('its words are whole on a phone in ${locale.languageCode}', (
      tester,
    ) async {
      void expectWhole() {
        for (final words in tester.renderObjectList<RenderParagraph>(
          find.descendant(of: field, matching: find.byType(RichText)),
        )) {
          expect(
            words.didExceedMaxLines,
            isFalse,
            reason: words.text.toPlainText(),
          );
        }
      }

      for (final isLimited in [false, true]) {
        await open(tester, isLimited: isLimited, locale: locale);
        expectWhole();
      }
      form.currentState!.validate();
      await tester.pumpAndSettle();
      expectWhole();
    });
  }
}
