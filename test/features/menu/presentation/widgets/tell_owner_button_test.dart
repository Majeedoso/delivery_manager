import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/tell_owner_button.dart';
import 'package:delivery_manager/features/places/domain/usecases/places_usecases.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/locator.dart';
import '../../../../helpers/pump.dart';

/// "Tell the owner", on a restaurant's menu and a store's products (the
/// owner's choice, 2026-12-30): one notification, only when the manager
/// asks, in their own words.
void main() {
  late MockTellPlaceOwnerUseCase tellOwner;
  final en = lookupAppLocalizations(const Locale('en'));

  setUpAll(registerFallbacks);

  setUp(() {
    tellOwner = MockTellPlaceOwnerUseCase();
    registerUseCase<TellPlaceOwnerUseCase>(tellOwner);
  });

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await pumpInPage(
      tester,
      const TellOwnerButton(placeId: 5),
      locale: locale,
    );
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester, String message) async {
    await tester.enterText(find.byType(TextFormField), message);
    await tester.pump();
    await tester.tap(find.text(en.sendMessage));
    await tester.pump();
  }

  void answer(Either<Failure, void> result) =>
      when(() => tellOwner(any())).thenAnswer((_) async => result);

  testWidgets('it sends the words, once, and says so', (tester) async {
    answer(const Right(null));
    await open(tester);
    expect(find.text(en.tellPlaceOwnerHint), findsOneWidget);

    await send(tester, '  Two prices corrected  ');
    await tester.pumpAndSettle();

    verify(() => tellOwner((id: 5, message: 'Two prices corrected'))).called(1);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(en.ownerTold), findsOneWidget);
  });

  // The owner reads it in its notification alone, where Android cuts a longer
  // text (2026-12-31)
  testWidgets('it takes 300 letters', (tester) async {
    await open(tester);

    expect(
      tester.widget<TextField>(find.byType(TextField)).maxLength,
      300,
    );
  });

  testWidgets('without a word nothing is sent', (tester) async {
    await open(tester);

    await send(tester, '   ');
    await tester.pumpAndSettle();

    expect(find.text(en.ownerMessageRequired), findsOneWidget);
    verifyNever(() => tellOwner(any()));
  });

  testWidgets('refused: the words stay, with the reason, to send them again', (
    tester,
  ) async {
    answer(const Left(ServerFailure('This owner has no phone yet')));
    await open(tester);

    await send(tester, 'Two prices corrected');
    await tester.pumpAndSettle();
    expect(find.text('This owner has no phone yet'), findsOneWidget);
    expect(find.text('Two prices corrected'), findsOneWidget);

    answer(const Right(null));
    await tester.tap(find.text(en.sendMessage));
    await tester.pumpAndSettle();
    expect(find.text(en.ownerTold), findsOneWidget);
  });

  testWidgets('while it is sent, a second tap sends nothing and the dialog '
      'stays', (tester) async {
    final answered = Completer<Either<Failure, void>>();
    when(() => tellOwner(any())).thenAnswer((_) => answered.future);
    await open(tester);

    await send(tester, 'Two prices corrected');
    await tester.tap(find.text(en.sendMessage));
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(find.byType(AlertDialog), findsOneWidget);
    verify(() => tellOwner(any())).called(1);

    answered.complete(const Right(null));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('cancelled: nothing is sent', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextFormField), 'Two prices');
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(en.ownerTold), findsNothing);
    verifyNever(() => tellOwner(any()));
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await open(tester, locale: locale);

      expect(find.text(l10n.tellPlaceOwner), findsOneWidget);
      expect(find.text(l10n.ownerMessage), findsOneWidget);
      expect(find.text(l10n.sendMessage), findsOneWidget);
    });
  }
}
