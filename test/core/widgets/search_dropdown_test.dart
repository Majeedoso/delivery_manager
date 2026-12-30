import 'package:delivery_manager/core/widgets/search_dropdown.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

/// A list with a search at its top (the owner's ask, 2026-12-27).
void main() {
  const names = {
    null: 'All of them',
    1: 'Farines et semoules',
    2: 'Épices',
    3: 'الأحشاء',
    // As long as a name may be
    4: 'Pâtes, riz et légumes secs 123',
  };
  final field = find.byKey(const ValueKey('things'));
  final search = find.byKey(const ValueKey('things.search'));

  /// Shows the list, and gives what was chosen in it.
  Future<List<int?>> open(
    WidgetTester tester, {
    int? chosen,
    Locale locale = const Locale('en'),
    bool enabled = true,
  }) async {
    final choices = <int?>[];
    await pumpPage(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SearchDropdown(
            identifier: 'things',
            label: 'Things',
            chosen: chosen,
            choices: names,
            alwaysShown: const {null},
            onChosen: enabled
                ? (id) => setState(() {
                    chosen = id;
                    choices.add(id);
                  })
                : null,
          ),
        ),
      ),
      locale: locale,
    );
    await tester.tap(field);
    await tester.pumpAndSettle();
    return choices;
  }

  testWidgets('shows all there is, and gives the one tapped', (tester) async {
    final choices = await open(tester);
    for (final name in names.values) {
      expect(find.text(name), findsWidgets);
    }
    await tester.tap(find.text('Épices').last);
    await tester.pumpAndSettle();

    expect(choices, [2]);
    expect(find.text('Épices'), findsOneWidget);
    expect(search, findsNothing);
  });

  testWidgets('the words typed keep what they find, and what always stays', (
    tester,
  ) async {
    final choices = await open(tester);
    await tester.enterText(search, 'EPIC');
    await tester.pumpAndSettle();
    expect(find.text('Épices'), findsOneWidget);
    expect(find.text('Farines et semoules'), findsNothing);
    expect(find.text('All of them'), findsWidgets);

    await tester.enterText(search, 'الاحشاء');
    await tester.pumpAndSettle();
    expect(find.text('Épices'), findsNothing);
    await tester.tap(find.text('الأحشاء'));
    await tester.pumpAndSettle();
    expect(choices, [3]);
  });

  testWidgets('the one without an id can be chosen again', (tester) async {
    final choices = await open(tester, chosen: 1);
    await tester.tap(find.text('All of them').last);
    await tester.pumpAndSettle();

    expect(choices, [null]);
    expect(find.text('All of them'), findsOneWidget);
  });

  testWidgets('opened again, it shows everything', (tester) async {
    await open(tester);
    await tester.enterText(search, 'far');
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 770));
    await tester.pumpAndSettle();

    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.text('Épices'), findsOneWidget);
    expect(tester.widget<TextField>(search).controller!.text, isEmpty);
  });

  testWidgets('closed while nothing can be chosen', (tester) async {
    await open(tester, enabled: false);

    expect(search, findsNothing);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('its search and what it finds stay above the keyboard, in '
        '${locale.languageCode}', (tester) async {
      const keyboard = 300.0;
      await open(tester, locale: locale);
      tester.view.viewInsets = FakeViewPadding(
        bottom: keyboard * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await tester.enterText(search, 'secs');
      await tester.pumpAndSettle();

      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      final found = tester.getRect(find.text(names[4]!));
      expect(found.bottom, lessThan(screen.height - keyboard));
      expect(found.left, greaterThan(0));
      expect(found.right, lessThan(screen.width));
      expect(tester.getRect(search).top, greaterThanOrEqualTo(0));
      expect(
        find.text(lookupAppLocalizations(locale).search),
        findsOneWidget,
        reason: 'the search says what it is',
      );
    });
  }
}
