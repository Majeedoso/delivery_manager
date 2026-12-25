import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_event.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_state.dart';
import 'package:delivery_manager/features/kinds/presentation/screens/kind_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// The form that adds a kind of place to the customer's home or edits one: a
/// picture, a name in the three languages and, for a new one, what its places
/// work like.
void main() {
  late MockKindsBloc bloc;
  late StreamController<KindsState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  final bakeries = KindModel.fromJson(
    kindJson(
      id: 3,
      nameAr: 'المخابز',
      nameFr: 'Boulangeries',
      nameEn: 'Bakeries',
      storeType: 'store',
    ),
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockKindsBloc();
    states = StreamController<KindsState>.broadcast();
    whenListen(bloc, states.stream, initialState: const KindsState());
  });

  tearDown(() => states.close());

  /// Opens the form over a page, and returns what it will close with.
  Future<Future<Object?>> open(
    WidgetTester tester, {
    Kind? kind,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => pumpOpener<Object?>(
    tester,
    (context) => Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => BlocProvider<KindsBloc>.value(
          value: bloc,
          child: KindScreen(kind: kind),
        ),
      ),
    ),
    locale: locale,
    themeMode: themeMode,
  );

  Finder name(String language) => find.byKey(ValueKey('kind.name.$language'));

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  /// What the form sent.
  KindDraft sent() =>
      (verify(() => bloc.add(captureAny())).captured.single as SaveKindEvent)
          .draft;

  Future<void> writeNames(WidgetTester tester) async {
    await tester.enterText(name('ar'), ' المخابز ');
    await tester.enterText(name('fr'), 'Boulangeries');
    await tester.enterText(name('en'), 'Bakeries');
  }

  Future<void> pick(WidgetTester tester) async {
    await tester.ensureVisible(find.bySemanticsIdentifier('kind.photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsIdentifier('kind.photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.chooseFromGallery));
    await settleFiles(tester);
  }

  group('a new kind', () {
    testWidgets('three names and what it works like, hidden until it is '
        'switched on', (tester) async {
      await open(tester);
      expect(find.text(en.addKind), findsOneWidget);
      expect(find.text(en.newKindHint), findsOneWidget);

      await writeNames(tester);
      await tapText(tester, en.store);
      await tapText(tester, en.save);

      expect(
        sent(),
        const KindDraft(
          nameAr: 'المخابز',
          nameFr: 'Boulangeries',
          nameEn: 'Bakeries',
          isStore: true,
          isActive: false,
        ),
      );
    });

    testWidgets('works like a restaurant when nothing else is chosen', (
      tester,
    ) async {
      await open(tester);
      await writeNames(tester);
      await tapText(tester, en.save);

      expect(sent().isStore, isFalse);
    });

    testWidgets('a name missing: nothing is sent, and it says so', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(name('fr'), 'Boulangeries');
      await tester.enterText(name('en'), '  ');
      await tapText(tester, en.save);

      expect(find.text(en.kindNameRequired), findsNWidgets(2));
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('a name is 30 characters at most, as the server takes', (
      tester,
    ) async {
      await open(tester);
      await writeNames(tester);
      await tester.enterText(name('fr'), 'x' * 40);
      await tapText(tester, en.save);

      expect(sent().nameFr, 'x' * 30);
    });
  });

  group('the picture', () {
    testWidgets('framed square and kept in PNG: a transparent background '
        'stays', (tester) async {
      await open(tester);
      await writeNames(tester);
      await pick(tester);

      expect(imageCropper.format, ImageCompressFormat.png);
      expect(
        imageCropper.aspectRatio,
        const CropAspectRatio(ratioX: 1, ratioY: 1),
      );
      expect(imageCropper.maxSize, (600, 600));

      await tapText(tester, en.save);
      expect(sent().picture!.path, imageCropper.cropped.single);
    });

    testWidgets('of a kind can be changed, not removed: only the one just '
        'picked can be', (tester) async {
      await open(tester, kind: bakeries);
      expect(find.text(en.remove), findsNothing);

      await pick(tester);
      await tapText(tester, en.remove);
      expect(find.text(en.remove), findsNothing);
      await tapText(tester, en.save);

      expect(sent().picture, isNull);
    });
  });

  testWidgets('a kind opens filled in, and is saved under its own id', (
    tester,
  ) async {
    await open(tester, kind: bakeries);
    expect(find.text(en.editKind), findsOneWidget);
    expect(find.text('المخابز'), findsOneWidget);
    expect(find.text('Boulangeries'), findsOneWidget);
    // What it works like is chosen once
    expect(find.text(en.kindWorksLike), findsNothing);
    expect(find.text(en.newKindHint), findsNothing);

    await tester.enterText(name('en'), 'Bakery shops');
    await tapText(tester, en.save);

    expect(
      sent(),
      const KindDraft(
        id: 3,
        nameAr: 'المخابز',
        nameFr: 'Boulangeries',
        nameEn: 'Bakery shops',
      ),
    );
  });

  group('the answer', () {
    testWidgets('while it is sent, nothing can be tapped', (tester) async {
      await open(tester, kind: bakeries);
      states.add(const KindsState(isSaving: true));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text(en.save), warnIfMissed: false);
      await tester.pump();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('saved, the form closes with every kind and says so', (
      tester,
    ) async {
      final closed = await open(tester);
      states.add(KindsState(kinds: [bakeries], saved: true));
      await tester.pumpAndSettle();

      expect(await closed, [bakeries]);
      expect(find.byType(KindScreen), findsNothing);
      expect(find.text(en.kindSaved), findsOneWidget);
    });

    testWidgets('refused, it stays with what was typed and says why', (
      tester,
    ) async {
      await open(tester);
      await writeNames(tester);
      states.add(const KindsState(actionFailure: 'Image trop lourde'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Image trop lourde'), findsOneWidget);
      expect(find.text('Bakeries'), findsOneWidget);
    });
  });

  group('leaving', () {
    Future<void> goBack(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    testWidgets('untouched, it closes at once', (tester) async {
      final closed = await open(tester, kind: bakeries);
      await goBack(tester);

      expect(await closed, isNull);
      expect(find.byType(KindScreen), findsNothing);
    });

    testWidgets('with something changed, it asks first', (tester) async {
      final closed = await open(tester);
      await tapText(tester, en.store);
      await goBack(tester);
      expect(find.text(en.unsavedChanges), findsOneWidget);

      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();
      expect(await closed, isNull);
    });
  });

  testWidgets('can be read in dark mode', (tester) async {
    await open(tester, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await open(tester, locale: locale);
      await tapText(tester, l10n.save);

      expect(find.text(l10n.kindNameRequired), findsNWidgets(3));
      for (final words in [
        l10n.nameInArabic,
        l10n.nameInFrench,
        l10n.nameInEnglish,
        l10n.kindWorksLike,
        l10n.kindWorksLikeHint,
        l10n.newKindHint,
      ]) {
        await tester.ensureVisible(find.text(words));
      }
    });
  }
}
