import 'package:delivery_manager/core/widgets/weight_field.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/locator.dart';
import '../../helpers/pump.dart';

/// The weight of a dish or a product (the owner's ask, 2026-12-31): asked for
/// while the manager limits what a driver carries, as the server does, and
/// typed in grams or in kilograms (the owner's ask, 2027-01-01). The same file
/// in the Restaurant, Store and Manager apps.
void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final form = GlobalKey<FormState>();
  final field = find.byType(WeightField);
  final number = find.descendant(
    of: field,
    matching: find.byType(EditableText),
  );

  /// What the page reads and writes: grams, whichever unit is chosen.
  late TextEditingController grams;

  Future<void> open(
    WidgetTester tester, {
    bool isLimited = true,
    bool isPortion = false,
    String weight = '',
    Locale locale = const Locale('en'),
  }) {
    grams = TextEditingController(text: weight);
    addTearDown(grams.dispose);
    publicSettings.values['weight_limit_enabled'] = isLimited;
    return pumpPage(
      tester,
      Scaffold(
        body: Form(
          key: form,
          // The margins of the pages it is on
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: WeightField(controller: grams, isPortion: isPortion),
          ),
        ),
      ),
      locale: locale,
    );
  }

  Future<void> choose(WidgetTester tester, String unit) async {
    await tester.tap(find.text(unit));
    await tester.pump();
  }

  (String, String) shown(WidgetTester tester) => (
    tester.widget<EditableText>(number).controller.text,
    tester
            .widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>))
            .selected
            .single
        ? 'kg'
        : 'g',
  );

  Future<void> expectTaken(
    WidgetTester tester,
    String written,
    bool isTaken, {
    int most = 100,
  }) async {
    await tester.enterText(number, written);
    expect(form.currentState!.validate(), isTaken, reason: '"$written"');
    await tester.pump();
    expect(
      find.text(en.itemWeightInvalid(most)),
      isTaken ? findsNothing : findsOneWidget,
      reason: '"$written"',
    );
  }

  for (final (isLimited, label) in [
    (false, 'Weight (optional)'),
    (true, 'Weight'),
  ]) {
    testWidgets('"$label", in grams: from 1 g to 100 kg', (tester) async {
      await open(tester, isLimited: isLimited);
      expect(find.text(label), findsOneWidget);

      await expectTaken(tester, '', !isLimited);
      await expectTaken(tester, '0', false);
      await expectTaken(tester, '1', true);
      await expectTaken(tester, '100000', true);
      await expectTaken(tester, '100001', false);
    });

    testWidgets('"$label", in kilograms: the same', (tester) async {
      await open(tester, isLimited: isLimited);
      await choose(tester, 'kg');

      await expectTaken(tester, '', !isLimited);
      for (final (written, weight) in [
        ('5', '5000'),
        ('1.5', '1500'),
        ('1,5', '1500'),
        ('0.25', '250'),
        ('0.001', '1'),
        ('100', '100000'),
      ]) {
        await expectTaken(tester, written, true);
        expect(grams.text, weight, reason: '"$written"');
      }
      for (final written in ['0', '0.0001', '100.01', '.', '1.5.5']) {
        await expectTaken(tester, written, false);
      }
    });
  }

  testWidgets('the unit chosen after the number: 5 typed, then "kg", is 5 kg', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(number, '5');
    expect(grams.text, '5');

    await choose(tester, 'kg');
    expect((shown(tester), grams.text), (('5', 'kg'), '5000'));

    await choose(tester, 'g');
    expect((shown(tester), grams.text), (('5', 'g'), '5'));
  });

  testWidgets('half a gram is refused', (tester) async {
    await open(tester, weight: '1500');
    await choose(tester, 'g');

    expect(shown(tester), ('1.5', 'g'));
    expect(form.currentState!.validate(), isFalse);
  });

  for (final (weight, number) in [
    ('', ('', 'g')),
    ('500', ('500', 'g')),
    ('1000', ('1', 'kg')),
    ('1500', ('1.5', 'kg')),
    ('100000', ('100', 'kg')),
  ]) {
    testWidgets('"$weight" grams are shown as $number, and change nothing', (
      tester,
    ) async {
      await open(tester, weight: weight, isLimited: false);

      expect(shown(tester), number);
      expect(grams.text, weight);
      expect(form.currentState!.validate(), isTrue);
    });
  }

  testWidgets('shows what the page writes; emptied, it keeps its unit', (
    tester,
  ) async {
    await open(tester);

    grams.text = '5000';
    await tester.pump();
    expect(shown(tester), ('5', 'kg'));

    grams.clear();
    await tester.pump();
    expect(shown(tester), ('', 'kg'));

    grams.text = '250';
    await tester.pump();
    expect(shown(tester), ('250', 'g'));
  });

  testWidgets('takes digits only, and a separator for kilograms', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(number, '1 500 g');
    expect(grams.text, '1500');

    await choose(tester, 'kg');
    await tester.enterText(number, '1,5 kg');
    expect((shown(tester).$1, grams.text), ('1,5', '1500'));
  });

  testWidgets('what a product is sold by: always needed, 25 kg at most', (
    tester,
  ) async {
    await open(tester, isLimited: false, isPortion: true);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text(en.itemWeightHint), findsNothing);

    await expectTaken(tester, '', false, most: 25);
    await expectTaken(tester, '25000', true, most: 25);
    await expectTaken(tester, '25001', false, most: 25);
  });

  testWidgets(
    '"Next" on the keyboard goes from the field before to the number',
    (tester) async {
      grams = TextEditingController();
      addTearDown(grams.dispose);
      await pumpPage(
        tester,
        Scaffold(
          body: Column(
            children: [
              const TextField(textInputAction: TextInputAction.next),
              WeightField(controller: grams),
            ],
          ),
        ),
      );

      await tester.showKeyboard(find.byType(TextField).first);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();

      expect(tester.widget<EditableText>(number).focusNode.hasFocus, isTrue);
    },
  );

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
      // Nor is a number cut from its unit: "1 / g" in French
      expect(
        lookupAppLocalizations(locale).itemWeightInvalid(100),
        isNot(contains(RegExp(r'\d '))),
      );
    });
  }
}
