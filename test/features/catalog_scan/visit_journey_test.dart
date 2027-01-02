import 'dart:convert';

import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/features/catalog_scan/data/datasource/catalog_database.dart';
import 'package:delivery_manager/features/catalog_scan/data/datasource/catalog_scan_remote_data_source.dart';
import 'package:delivery_manager/features/catalog_scan/data/repository/catalog_scan_repository_impl.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/scan_screen.dart';
import 'package:delivery_manager/l10n/app_localizations_en.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/api_json.dart';
import '../../helpers/fake_backend.dart';
import '../../helpers/locator.dart';
import '../../helpers/platform.dart';
import '../../helpers/pump.dart';

/// A visit to a shop from end to end: the pages, their blocs and the phone's
/// database as the app puts them together, the phone and the server alone
/// being played. What each part does by itself has its own tests.
void main() {
  final en = AppLocalizationsEn();
  const cola = '6134318001610';
  const lemonade = '054000000034';

  late _Server server;
  late CatalogDatabase phone;

  setUpAll(sqfliteFfiInit);
  setUp(() => server = _Server());

  /// Lets the photos reach the disk, which needs real time, and the requests
  /// come and go, which needs the test's.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester tester) async {
    phone = CatalogDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: '${testTempFolder.path}/catalog.db',
    );
    final repository = CatalogScanRepositoryImpl(
      database: phone,
      remoteDataSource: CatalogScanRemoteDataSource(
        dio: testDio(FakeBackend(), interceptors: [server]),
        logger: silentLogger(),
      ),
      userId: () async => 7,
    );
    await pumpPage(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CatalogSyncBloc(repository)),
          BlocProvider(
            create: (context) => ScanBloc(
              repository: repository,
              send: () =>
                  context.read<CatalogSyncBloc>().add(const SendChecksEvent()),
            ),
          ),
        ],
        child: const ScanScreen(),
      ),
      settle: false,
    );
    await settle(tester);
  }

  /// Android takes the app away, whatever it was doing.
  Future<void> killApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(phone.close);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  /// In place of the camera: the digits under the bars.
  Future<void> read(WidgetTester tester, String digits) async {
    await tap(tester, find.byTooltip(en.typeDigits));
    await tester.enterText(find.byType(TextField), digits);
    await tap(tester, find.text(en.search));
  }

  testWidgets('without internet, the app killed in the middle: everything '
      'reaches the server, once', (tester) async {
    await openApp(tester);
    await tap(tester, find.text(en.download));
    expect(find.text(en.pointAtBarcode), findsOneWidget);

    // No network in the shop
    server.isOutOfReach = true;
    await tap(tester, find.text(en.startVisit));
    for (final (field, typed) in [
      ('place', 'Superette Nour'),
      ('city', 'Blida'),
    ]) {
      await tester.enterText(find.byKey(ValueKey('visit.$field')), typed);
    }
    await tap(tester, find.widgetWithText(FilledButton, en.startVisit));
    expect(find.text('Superette Nour · Blida'), findsOneWidget);

    // One that is right: one tap, then its photo
    await read(tester, cola);
    expect(find.text(en.productNotVerified), findsOneWidget);
    await tap(tester, find.text(en.itIsRight));
    expect(imagePicker.sources, [ImageSource.camera]);
    expect(find.text('Cola Amazone 1 L'), findsOneWidget);
    expect(find.text(en.productsChecked(1)), findsOneWidget);

    // One the catalog does not have
    await read(tester, '0$lemonade');
    expect(find.text(en.notInCatalog), findsOneWidget);
    await tap(tester, find.text(en.addToCatalog));
    for (final (field, typed) in [('name', 'Limonade'), ('size', '1L')]) {
      await tester.enterText(
        find.byKey(ValueKey('catalogProduct.$field')),
        typed,
      );
    }
    await tap(tester, find.text(en.save));
    expect(find.text(en.productsChecked(2)), findsOneWidget);

    await killApp(tester);
    await openApp(tester);
    expect(find.text('Superette Nour · Blida'), findsOneWidget);
    expect(find.text(en.productsChecked(2)), findsOneWidget);
    await read(tester, cola);
    expect(find.text(en.alreadyChecked), findsOneWidget);
    expect(server.checks, isEmpty);

    // Back in town: the answer to the first check is lost on its way
    server
      ..isOutOfReach = false
      ..losesAnAnswer = true;
    await tap(tester, find.byTooltip(en.toSend));
    await tap(tester, find.text(en.sendNow));
    expect(find.text(en.noInternetConnection), findsOneWidget);
    await tap(tester, find.text(en.sendNow));
    expect(server.received, 3);
    expect(server.checks.values.map((check) => check['result']), [
      'confirmed',
      'added',
    ]);
    expect(server.photosOf, [server.checks.keys.first]);
    expect(
      {for (final check in server.checks.values) check['visit_uuid']},
      {server.visits.keys.single},
    );
    // (a tap above the sheet closes it)
    await tester.tapAt(const Offset(20, 20));
    await settle(tester);

    // What the server says of them is on the phone now
    await read(tester, lemonade);
    expect(find.text(en.alreadyChecked), findsOneWidget);
    expect(find.text('Limonade'), findsOneWidget);

    await tap(tester, find.text('Superette Nour · Blida'));
    for (final (label, number) in [
      (en.visitScanned, 4),
      (en.resultConfirmed, 1),
      (en.resultAdded, 1),
      (en.photosTaken, 1),
      (en.toSend, 0),
    ]) {
      expect(
        find.descendant(
          of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
          matching: find.text('$number'),
        ),
        findsOneWidget,
        reason: label,
      );
    }
    await tap(tester, find.text(en.finishVisit));
    expect(find.text(en.startVisit), findsOneWidget);
    expect(
      server.visits.values.single,
      allOf(
        containsPair('place', 'Superette Nour'),
        containsPair('city', 'Blida'),
        containsPair('scanned', 4),
        containsPair('finished_at', isNotNull),
      ),
    );
  });
}

/// What a phone in a shop asks of the server: each check is kept once, however
/// often it is sent, and its fields are written on the product.
class _Server extends Interceptor {
  final _products = {
    812: catalogProductJson(
      id: 812,
      status: 'imported',
      name: 'Cola',
      brand: 'Amazone',
      size: '1 L',
      unit: 'piece',
      barcode: '6134318001610',
      // (good to recognise it, not to sell it)
      imageUrl: 'http://test.local/storage/catalog/off/6134318001610.jpg',
      source: 'openfoodfacts',
      verifiedAt: null,
    ),
  };

  /// Each check by its uuid, in the order they came first.
  final checks = <String, Map<String, dynamic>>{};
  final _answers = <String, Map<String, dynamic>>{};

  /// The uuid of each check that came with its photo.
  final photosOf = <String>{};
  final visits = <String, Map<String, dynamic>>{};

  /// How many times a check arrived.
  int received = 0;

  bool isOutOfReach = false;

  /// The next check is written, and its answer never comes back.
  bool losesAnAnswer = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final lost = DioException.connectionError(
      requestOptions: options,
      reason: 'no network',
    );
    if (isOutOfReach) return handler.reject(lost);

    final data = options.data;
    final answer = switch (options.path) {
      ApiConstance.catalogSyncPath => catalogSyncJson([..._products.values]),
      ApiConstance.catalogChecksPath => ok(_write(data as FormData)),
      final path => ok(
        visits[path.split('/').last] = data as Map<String, dynamic>,
      ),
    };
    if (losesAnAnswer && data is FormData) {
      losesAnAnswer = false;
      return handler.reject(lost);
    }
    handler.resolve(
      Response(requestOptions: options, statusCode: 200, data: answer),
    );
  }

  Map<String, dynamic> _write(FormData data) {
    received++;
    final check =
        jsonDecode(data.fields.single.value) as Map<String, dynamic>;
    final uuid = check['uuid'] as String;
    if (data.files.isNotEmpty) photosOf.add(uuid);
    return _answers[uuid] ??= () {
      checks[uuid] = check;
      final id = check['product_id'] as int? ?? 900 + checks.length;
      _products[id] = {
        ...(_products[id] ?? catalogProductJson()),
        'id': id,
        'status': 'verified',
        'barcode': check['barcode'],
        // (none on one that is right)
        ...?check['fields'] as Map<String, dynamic>?,
      };
      return {
        'check': catalogCheckJson(uuid: uuid),
        'product': _products[id],
      };
    }();
  }
}
