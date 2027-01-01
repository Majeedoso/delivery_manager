import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_options_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../drag.dart';

/// A restaurant's options in the manager's hands (the owner's ask,
/// 2026-12-30): each written once, then ticked on the dishes that take it. Its
/// ingredients have the same page, in their own words (2027-01-01).
void main() {
  late MockMenuOptionsBloc bloc;
  late StreamController<MenuListState<MenuOption>> states;
  final en = lookupAppLocalizations(const Locale('en'));

  const olives = MenuOption(id: 1, name: 'Olives', dishes: 2);
  const onions = MenuOption(id: 2, name: 'Onions');
  const options = MenuListState<MenuOption>(
    status: MenuListStatus.loaded,
    rows: [olives, onions],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockMenuOptionsBloc();
    states = StreamController<MenuListState<MenuOption>>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    MenuListState<MenuOption> state = options,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    bool isIngredients = false,
  }) {
    whenListen(bloc, states.stream, initialState: state);
    return pumpPage(
      tester,
      MenuOptionsScreen(isIngredients: isIngredients),
      locale: locale,
      themeMode: themeMode,
      blocs: [BlocProvider<MenuOptionsBloc>.value(value: bloc)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<MenuListEvent> added() => verify(
    () => bloc.add(captureAny()),
  ).captured.cast<MenuListEvent>();

  final newName = find.byKey(const ValueKey('menuOptions.new'));
  Finder inDialog(Finder finder) =>
      find.descendant(of: find.byType(AlertDialog), matching: finder);

  /// Lets the page hear [state].
  Future<void> answer(
    WidgetTester tester,
    MenuListState<MenuOption> state,
  ) async {
    states.add(state);
    await tester.pumpAndSettle();
  }

  testWidgets('it opens on the options and how many dishes have them', (
    tester,
  ) async {
    await pump(tester);

    expect(added(), [const LoadMenuListEvent()]);
    expect(find.text(en.menuOptions), findsOneWidget);
    expect(find.text('Olives'), findsOneWidget);
    expect(find.text('On 2 dishes'), findsOneWidget);
    expect(find.text('Onions'), findsOneWidget);
    expect(find.text('On no dish yet'), findsOneWidget);
  });

  group('adding one', () {
    testWidgets('sends its name, and empties the field once it is in the '
        'list', (tester) async {
      await pump(tester);
      added();

      await tester.enterText(newName, ' Cheese ');
      await tester.tap(find.byTooltip(en.addOption));
      expect(added(), [const SaveOptionEvent(name: 'Cheese')]);
      await answer(tester, options.copyWith(isSaving: true));
      expect(find.text(' Cheese '), findsOneWidget);

      await answer(
        tester,
        options.copyWith(
          rows: const [olives, onions, MenuOption(id: 3, name: 'Cheese')],
        ),
      );
      expect(find.text(' Cheese '), findsNothing);
      expect(find.text('Cheese'), findsOneWidget);
    });

    testWidgets('refused, the name stays to be corrected', (tester) async {
      await pump(tester);

      await tester.enterText(newName, 'olives');
      await answer(tester, options.copyWith(isSaving: true));
      states.add(
        options.copyWith(actionFailure: 'An option of this name exists'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('An option of this name exists'), findsOneWidget);
      expect(find.text('olives'), findsOneWidget);
    });

    testWidgets('without a name, nothing is sent', (tester) async {
      await pump(tester);
      added();

      await tester.enterText(newName, '  ');
      await tester.tap(find.byTooltip(en.addOption));

      verifyNever(() => bloc.add(any()));
    });
  });

  group('its switch', () {
    testWidgets('is on, and switches one off for every dish', (tester) async {
      await pump(tester);
      added();
      expect(find.text(en.itemUnavailable), findsNothing);

      await tester.tap(find.byType(Switch).first);
      expect(added(), const [SwitchMenuRowEvent(1, false)]);
    });

    testWidgets('off, says so under the name, its dishes kept, and back on', (
      tester,
    ) async {
      await pump(
        tester,
        state: options.copyWith(rows: [olives.withAvailable(false), onions]),
      );
      added();
      expect(find.text('On 2 dishes'), findsOneWidget);
      expect(find.text(en.itemUnavailable), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);

      await tester.tap(find.byType(Switch).first);
      expect(added(), const [SwitchMenuRowEvent(1, true)]);
    });
  });

  testWidgets('a tap renames one; the same name sends nothing', (tester) async {
    await pump(tester);
    added();

    await tester.tap(find.text('Olives'));
    await tester.pumpAndSettle();
    expect(find.text(en.renameOption), findsOneWidget);
    await tester.tap(inDialog(find.text(en.save)));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any()));

    await tester.tap(find.text('Olives'));
    await tester.pumpAndSettle();
    await tester.enterText(inDialog(find.byType(TextField)), 'Black olives');
    await tester.tap(inDialog(find.text(en.save)));
    await tester.pumpAndSettle();
    expect(added(), [const SaveOptionEvent(id: 1, name: 'Black olives')]);
  });

  testWidgets('one is deleted only once confirmed, with the dishes that lose '
      'it', (tester) async {
    await pump(tester);
    added();

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(
      find.text('Delete Olives? It leaves the 2 dishes that have it.'),
      findsOneWidget,
    );
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any()));

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.delete));
    await tester.pumpAndSettle();
    expect(added(), [const DeleteMenuRowEvent(1)]);
  });

  testWidgets('its handle drags one to another place', (tester) async {
    await pump(tester);
    added();

    await dragFirstRowDown(tester);

    expect(added(), const [MoveMenuRowEvent(0, 1)]);
  });

  testWidgets('while a change is on its way, nothing else can change', (
    tester,
  ) async {
    await pump(tester, state: options.copyWith(isSaving: true));
    added();

    await tester.enterText(newName, 'Cheese');
    await tester.tap(find.byTooltip(en.addOption));
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.tap(find.byType(Switch).first);
    await tester.tap(find.text('Olives'));
    await dragFirstRowDown(tester);

    expect(find.byType(AlertDialog), findsNothing);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('not read: why, and no option can be added yet', (tester) async {
    await pump(
      tester,
      state: const MenuListState(
        status: MenuListStatus.error,
        errorMessage: 'Server down',
      ),
    );
    added();
    expect(find.text('Server down'), findsOneWidget);
    expect(newName, findsNothing);

    await tester.tap(find.text(en.retry));
    expect(added(), [const LoadMenuListEvent()]);
  });

  testWidgets('without an option it says what they are for', (tester) async {
    await pump(tester, state: const MenuListState(status: MenuListStatus.loaded));

    expect(find.text(en.optionsEmpty), findsOneWidget);
    expect(newName, findsOneWidget);
  });

  group('the ingredients', () {
    /// The restaurant is out of tomatoes, and of the basil no dish has.
    const out = MenuListState<MenuOption>(
      status: MenuListStatus.loaded,
      rows: [
        MenuOption(id: 1, name: 'Tomato', dishes: 3, isAvailable: false),
        MenuOption(id: 2, name: 'Basil', isAvailable: false),
      ],
    );

    testWidgets('are added in their own words', (tester) async {
      await pump(
        tester,
        isIngredients: true,
        state: const MenuListState(status: MenuListStatus.loaded),
      );
      added();
      expect(find.text(en.ingredients), findsOneWidget);
      expect(find.text(en.ingredientsEmpty), findsOneWidget);
      expect(find.text(en.ingredientName), findsOneWidget);

      await tester.enterText(newName, 'Tomato');
      await tester.tap(find.byTooltip(en.addIngredient));
      expect(added(), [const SaveOptionEvent(name: 'Tomato')]);
    });

    testWidgets('one switched off says its dishes cannot be ordered', (
      tester,
    ) async {
      await pump(tester, isIngredients: true, state: out);
      added();

      for (final (name, text) in [
        ('Tomato', en.ingredientOff(3)),
        ('Basil', en.itemUnavailable),
      ]) {
        expect(
          find.descendant(
            of: find.widgetWithText(ListTile, name),
            matching: find.text(text),
          ),
          findsOneWidget,
        );
      }

      await tester.tap(find.byType(Switch).first);
      expect(added(), const [SwitchMenuRowEvent(1, true)]);
    });

    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);

      testWidgets('are renamed and deleted in ${locale.languageCode}, whole on '
          'a small phone', (tester) async {
        await pump(tester, isIngredients: true, state: out, locale: locale);
        usePhoneScreen(tester, size: const Size(320, 640));
        await tester.pumpAndSettle();
        expect(find.text(l10n.ingredientOff(3)), findsOneWidget);
        expectWholeWords(tester);

        await tester.tap(find.byTooltip(l10n.deleteIngredient).first);
        await tester.pumpAndSettle();
        expect(
          find.text(l10n.deleteIngredientQuestion('Tomato', 3)),
          findsOneWidget,
        );
        await tester.tap(find.text(l10n.cancel));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tomato'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.renameIngredient), findsOneWidget);
        expect(inDialog(find.text(l10n.ingredientName)), findsOneWidget);
      });
    }
  });

  testWidgets('can be read in dark mode', (tester) async {
    await pump(
      tester,
      state: options.copyWith(rows: [olives.withAvailable(false), onions]),
      themeMode: ThemeMode.dark,
    );

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await pump(
        tester,
        state: options.copyWith(
          rows: const [
            MenuOption(
              id: 4,
              name: 'Sauce algérienne maison, piquante',
              dishes: 34,
              isAvailable: false,
            ),
            onions,
          ],
        ),
        locale: locale,
      );
      expect(find.text(l10n.optionUsedBy(34)), findsOneWidget);
      expect(find.text(l10n.itemUnavailable), findsOneWidget);
      expectWholeWords(tester);
      usePhoneScreen(tester, size: const Size(320, 640));
      await tester.pumpAndSettle();
      expectWholeWords(tester);

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expect(find.text(l10n.deleteOption), findsOneWidget);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Onions'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.renameOption), findsOneWidget);
    });
  }
}
