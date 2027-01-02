import 'package:clock/clock.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/visit_sheet.dart';
import 'package:delivery_manager/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// Where the person is, then what was done there.
void main() {
  final en = AppLocalizationsEn();
  final now = DateTime(2027, 1, 10, 9);
  final visit = ShopVisit(
    uuid: 'v',
    place: 'Superette Nour',
    city: 'Blida',
    scanned: 40,
    startedAt: now,
  );
  const summary = VisitSummary(
    results: {
      CheckResult.confirmed: 20,
      CheckResult.corrected: 6,
      CheckResult.added: 5,
      CheckResult.toFinish: 3,
    },
    photos: 25,
    waiting: 12,
  );

  Future<Future<ShopVisit?>> open(
    WidgetTester tester, {
    ShopVisit? visit,
    VisitSummary? summary,
    Locale locale = const Locale('en'),
  }) => pumpOpener<ShopVisit>(
    tester,
    (context) => showModalBottomSheet<ShopVisit>(
      context: context,
      isScrollControlled: true,
      builder: (_) => VisitSheet(visit: visit, summary: summary),
    ),
    locale: locale,
  );

  Finder field(String name) => find.byKey(ValueKey('visit.$name'));

  testWidgets('a new one needs the shop\'s name alone', (tester) async {
    await withClock(Clock.fixed(now), () async {
      final result = await open(tester);
      expect(find.text(en.finishVisit), findsNothing);
      final start = find.widgetWithText(FilledButton, en.startVisit);
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(find.text(en.visitPlaceRequired), findsOneWidget);

      await tester.enterText(field('place'), '  Superette Nour ');
      await tester.enterText(field('city'), 'Blida');
      await tester.tap(start);
      await tester.pumpAndSettle();

      expect(find.byType(VisitSheet), findsNothing);
      final started = (await result)!;
      expect(started.uuid, hasLength(36));
      expect(
        started,
        ShopVisit(
          uuid: started.uuid,
          place: 'Superette Nour',
          city: 'Blida',
          startedAt: now,
        ),
      );
    });
  });

  testWidgets('one that goes on shows what was done, and may be '
      'corrected', (tester) async {
    final result = await open(tester, visit: visit, summary: summary);
    for (final (label, number) in [
      (en.visitScanned, 40),
      (en.resultConfirmed, 20),
      (en.resultCorrected, 6),
      (en.resultAdded, 5),
      (en.productToFinish, 3),
      (en.photosTaken, 25),
      (en.toSend, 12),
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
      expect(find.text('$number'), findsOneWidget, reason: label);
    }
    // (none was)
    expect(find.text(en.productRemoved), findsNothing);

    await tester.enterText(field('note'), 'Open until 20:00');
    await tester.tap(find.text(en.save));
    await tester.pumpAndSettle();
    expect(find.byType(VisitSheet), findsNothing);
    expect(await result, visit.copyWith(note: 'Open until 20:00'));
  });

  testWidgets('is finished at once, with what was typed', (tester) async {
    final end = now.add(const Duration(hours: 2));
    await withClock(Clock.fixed(end), () async {
      final result = await open(tester, visit: visit, summary: summary);
      await tester.enterText(field('address'), 'Rue des Frères');
      await tester.tap(find.text(en.finishVisit));
      await tester.pumpAndSettle();
      expect(find.byType(VisitSheet), findsNothing);
      expect(
        await result,
        visit.copyWith(address: 'Rue des Frères', finishedAt: end),
      );
    });
  });

  testWidgets('its words are as long as the server takes', (tester) async {
    await open(tester);
    for (final (name, longest) in [
      ('place', 120),
      ('city', 80),
      ('address', 255),
      ('note', 500),
    ]) {
      await tester.enterText(field(name), 'x' * 600);
      expect(
        tester.widget<TextFormField>(field(name)).controller!.text,
        hasLength(longest),
        reason: name,
      );
    }
  });

  for (final language in ['ar', 'fr', 'en']) {
    for (final isNew in [true, false]) {
      testWidgets('its words are whole in $language, for a '
          '${isNew ? 'new' : 'running'} visit', (tester) async {
        await open(
          tester,
          visit: isNew ? null : visit,
          summary: isNew ? null : summary,
          locale: Locale(language),
        );
        expectWholeWords(tester);
        expectReadable(tester);
      });
    }
  }
}
