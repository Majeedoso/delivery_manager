import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:delivery_manager/core/utils/search_text.dart';
import 'package:delivery_manager/core/utils/uuid.dart';
import 'package:delivery_manager/features/catalog/data/models/catalog_product_model.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/data/models/catalog_check_json.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:sqflite/sqflite.dart';

/// A check as the phone keeps it until the server has it.
typedef QueuedCheck = ({
  int id,
  int productId,
  Map<String, dynamic> body,
  File? photo,
});

/// The phone's copy of the catalog, and the work the server does not have yet
/// (the owner's plan, 2027-01-02).
///
/// `products` holds only what the server said. What a person said stays in
/// `outbox`, under their account, and a scan looks there first: the two are
/// never mixed up. The SQL is what an Android 7 phone knows (SQLite 3.9: no
/// `ON CONFLICT DO UPDATE`).
class CatalogDatabase {
  final DatabaseFactory? factory;

  /// Where the file is; the app's own folder when nothing is said.
  final String? path;

  CatalogDatabase({this.factory, this.path});

  static const _schema = [
    // Each product as the server wrote it, under what a scan looks for
    '''CREATE TABLE products (id INTEGER PRIMARY KEY, barcode TEXT,
      search TEXT NOT NULL, json TEXT NOT NULL)''',
    'CREATE INDEX products_barcode ON products (barcode)',
    'CREATE INDEX products_search ON products (search)',
    // Sent again while `sent_version` is behind `version`
    '''CREATE TABLE visits (uuid TEXT PRIMARY KEY, user_id INTEGER NOT NULL,
      place TEXT NOT NULL, city TEXT NOT NULL, address TEXT NOT NULL,
      note TEXT NOT NULL, scanned INTEGER NOT NULL, started_at INTEGER NOT NULL,
      finished_at INTEGER, version INTEGER NOT NULL,
      sent_version INTEGER NOT NULL)''',
    // `state`: draft (its photo is being taken), waiting, refused, sent or
    // in_review. `product_id`: below 0 for a product added on this phone
    '''CREATE TABLE outbox (id INTEGER PRIMARY KEY AUTOINCREMENT,
      uuid TEXT NOT NULL UNIQUE, user_id INTEGER NOT NULL, visit_uuid TEXT,
      product_id INTEGER, barcode TEXT, search TEXT NOT NULL,
      result TEXT NOT NULL, body TEXT NOT NULL, product TEXT NOT NULL,
      photo TEXT, state TEXT NOT NULL, error TEXT,
      checked_at INTEGER NOT NULL)''',
    'CREATE INDEX outbox_product ON outbox (product_id)',
    // Each person's last word on each product, and its last photo, until the
    // server has them
    '''CREATE VIEW unsent AS
      SELECT id, user_id, product_id, barcode, search, product, checked_at,
        (SELECT photo FROM outbox AS taken
          WHERE taken.product_id = latest.product_id
            AND taken.user_id = latest.user_id AND taken.photo IS NOT NULL
            AND taken.state IN ('draft', 'waiting')
          ORDER BY taken.id DESC LIMIT 1) AS photo
      FROM outbox AS latest
      WHERE state IN ('draft', 'waiting') AND NOT EXISTS (
        SELECT 1 FROM outbox AS later
          WHERE later.product_id = latest.product_id
            AND later.user_id = latest.user_id AND later.id > latest.id
            AND later.state IN ('draft', 'waiting'))''',
    'CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
  ];

  Future<Database>? _opening;
  late Directory _photos;

  Future<Database> _ready() async {
    try {
      return await (_opening ??= _open());
    } catch (_) {
      // Tried again the next time
      _opening = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final factory = this.factory ?? databaseFactory;
    final path = this.path ?? '${await factory.getDatabasesPath()}/catalog.db';
    _photos = await Directory(
      '${File(path).parent.path}/catalog_photos',
    ).create(recursive: true);
    final database = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, _) async {
          for (final statement in _schema) {
            await database.execute(statement);
          }
        },
      ),
    );
    await _tidy(database);
    return database;
  }

  /// What the last run left: a check whose photo was never taken (the app was
  /// closed while the camera was open) goes without it; those the server has
  /// had for a day are forgotten, and the photos nothing waits for.
  Future<void> _tidy(Database database) async {
    await database.update('outbox', {
      'state': 'waiting',
    }, where: "state = 'draft'");
    await database.delete(
      'outbox',
      where: '''state IN ('sent', 'in_review') AND checked_at < ?
        AND (visit_uuid IS NULL OR visit_uuid NOT IN
          (SELECT uuid FROM visits WHERE finished_at IS NULL))''',
      whereArgs: [
        clock.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch,
      ],
    );
    final waiting = {
      for (final row in await database.query(
        'outbox',
        columns: ['photo'],
        where: "state IN ('waiting', 'refused') AND photo IS NOT NULL",
      ))
        row['photo'],
    };
    await for (final photo in _photos.list()) {
      if (!waiting.contains(photo.uri.pathSegments.last)) await photo.delete();
    }
  }

  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    await (await opening)?.close();
  }

  /// What is kept beside the products: the `cursor` of the last page, when the
  /// whole catalog was last here (`synced_at`), its `categories` and `kinds`.
  Future<Map<String, String>> meta() async => {
    for (final row in await (await _ready()).query('meta'))
      row['key'] as String: row['value'] as String,
  };

  /// Writes products as the server sent them, and where the download stands,
  /// together: a download cut in the middle goes on from there.
  Future<void> saveProducts(
    List<Map<String, dynamic>> products,
    Map<String, String> meta,
  ) async {
    final database = await _ready();
    await database.transaction((write) async {
      final batch = write.batch();
      for (final product in products) {
        batch.insert(
          'products',
          _rowOf(product),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final MapEntry(:key, :value) in meta.entries) {
        batch.insert('meta', {
          'key': key,
          'value': value,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Map<String, Object?> _rowOf(Map<String, dynamic> json) {
    final product = CatalogProductModel.fromJson(json);
    return {
      'id': product.id,
      'barcode': product.barcode,
      'search': searchText(product.label),
      'json': jsonEncode(json),
    };
  }

  /// What this person last said of a product, else what the catalog says.
  Future<FoundProduct> find(int userId, String barcode) async {
    final database = await _ready();
    final mine = await database.query(
      'unsent',
      where: 'user_id = ? AND barcode = ?',
      whereArgs: [userId, barcode],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (mine.firstOrNull case final row?) return _foundIn(row);

    // (one they gave another barcode is not under this one any more)
    final known = await database.rawQuery(
      '''SELECT id AS product_id, json AS product,
          (SELECT MAX(checked_at) FROM outbox
            WHERE product_id = products.id AND user_id = ?
              AND state IN ('sent', 'in_review')) AS checked_at
        FROM products WHERE barcode = ?
          AND id NOT IN (SELECT product_id FROM unsent WHERE user_id = ?)''',
      [userId, barcode, userId],
    );
    if (known.firstOrNull case final row?) return _foundIn(row);

    // One they added, kept by the server for a decision
    final inReview = await database.query(
      'outbox',
      columns: ['product_id', 'product', 'checked_at'],
      where: "user_id = ? AND barcode = ? AND state = 'in_review'",
      whereArgs: [userId, barcode],
      orderBy: 'id DESC',
      limit: 1,
    );
    return switch (inReview.firstOrNull) {
      null => const FoundProduct(),
      final row => _foundIn(row),
    };
  }

  FoundProduct _foundIn(Map<String, Object?> row) => FoundProduct(
    product: _productIn(row),
    photo: _photoNamed(row['photo']),
    checkedAt: _timeOf(row['checked_at']),
  );

  CatalogProduct _productIn(Map<String, Object?> row) =>
      CatalogProductModel.fromJson({
        ...jsonDecode(row['product'] as String) as Map<String, dynamic>,
        'id': row['product_id'],
      });

  File? _photoNamed(Object? name) =>
      name == null ? null : File('${_photos.path}/$name');

  static DateTime? _timeOf(Object? milliseconds) => milliseconds is int
      ? DateTime.fromMillisecondsSinceEpoch(milliseconds)
      : null;

  /// Another product that reads the same, still in the catalog.
  Future<CatalogProduct?> twinOf(int userId, CatalogDraft draft) async {
    final search = searchText(
      productLabel(draft.name, draft.brand, draft.size),
    );
    if (search.isEmpty) return null;
    final rows = await (await _ready()).rawQuery(
      '''SELECT product_id, product FROM unsent
          WHERE user_id = ? AND search = ?
        UNION ALL SELECT id, json FROM products WHERE search = ?
          AND id NOT IN (SELECT product_id FROM unsent WHERE user_id = ?)''',
      [userId, search, search, userId],
    );
    return rows
        .map(_productIn)
        .where(
          (product) =>
              product.status != ProductStatus.removed &&
              (product.barcode ?? '') != draft.barcode,
        )
        .firstOrNull;
  }

  /// Writes a check in the visit that goes on, its photo copied first, and
  /// gives its id.
  Future<String> keep(
    int userId,
    CatalogDraft draft, {
    required bool awaitsPhoto,
  }) async {
    final database = await _ready();
    final uuid = newUuid();
    final checkedAt = clock.now();
    final visit = await visitOf(userId);
    final product = checkedProduct(draft, checkedAt);
    final photo = await _keepPhoto(uuid, draft.photo);
    await database.transaction((write) async {
      final id = await write.insert('outbox', {
        'uuid': uuid,
        'user_id': userId,
        'visit_uuid': visit?.uuid,
        'product_id': draft.shown?.id,
        'barcode': product.barcode,
        'search': searchText(product.label),
        'result': resultOf(draft).key,
        'body': jsonEncode(
          checkJson(
            draft,
            uuid: uuid,
            checkedAt: checkedAt,
            visitUuid: visit?.uuid,
          ),
        ),
        'product': jsonEncode(CatalogProductModel.toJson(product)),
        'photo': photo,
        'state': awaitsPhoto ? 'draft' : 'waiting',
        'checked_at': checkedAt.millisecondsSinceEpoch,
      });
      if (draft.shown == null) {
        await write.update(
          'outbox',
          {'product_id': -id},
          where: 'id = ?',
          whereArgs: [id],
        );
      }
    });
    return uuid;
  }

  /// Copies a photo out of the cache, which Android empties when it likes, and
  /// gives its name.
  Future<String?> _keepPhoto(String uuid, File? photo) async {
    if (photo == null) return null;
    return (await photo.copy('${_photos.path}/$uuid.jpg')).uri.pathSegments.last;
  }

  Future<void> addPhoto(String uuid, File? photo) async {
    final database = await _ready();
    String? name;
    try {
      name = await _keepPhoto(uuid, photo);
    } finally {
      // A photo that could not be written does not hold back its check
      await database.update(
        'outbox',
        {'photo': name, 'state': 'waiting'},
        where: "uuid = ? AND state = 'draft'",
        whereArgs: [uuid],
      );
    }
  }

  /// The visit that goes on.
  Future<ShopVisit?> visitOf(int userId) async {
    final rows = await (await _ready()).query(
      'visits',
      where: 'user_id = ? AND finished_at IS NULL',
      whereArgs: [userId],
      orderBy: 'started_at DESC',
      limit: 1,
    );
    return rows.map(_visitIn).firstOrNull;
  }

  ShopVisit _visitIn(Map<String, Object?> row) => ShopVisit(
    uuid: row['uuid'] as String,
    place: row['place'] as String,
    city: row['city'] as String,
    address: row['address'] as String,
    note: row['note'] as String,
    scanned: row['scanned'] as int,
    startedAt: _timeOf(row['started_at'])!,
    finishedAt: _timeOf(row['finished_at']),
  );

  /// A barcode read counts in the visit that goes on.
  Future<void> countScan(int userId) async => (await _ready()).rawUpdate(
    '''UPDATE visits SET scanned = scanned + 1
      WHERE user_id = ? AND finished_at IS NULL''',
    [userId],
  );

  Future<void> saveVisit(int userId, ShopVisit visit) async {
    final database = await _ready();
    final values = {
      'place': visit.place,
      'city': visit.city,
      'address': visit.address,
      'note': visit.note,
      'finished_at': visit.finishedAt?.millisecondsSinceEpoch,
    };
    await database.transaction((write) async {
      final changed = await write.rawUpdate(
        '''UPDATE visits SET ${[for (final field in values.keys) '$field = ?'].join(', ')},
          version = version + 1 WHERE uuid = ?''',
        [...values.values, visit.uuid],
      );
      if (changed > 0) return;
      await write.insert('visits', {
        ...values,
        'uuid': visit.uuid,
        'user_id': userId,
        'scanned': 0,
        'started_at': visit.startedAt.millisecondsSinceEpoch,
        'version': 1,
        'sent_version': 0,
      });
    });
  }

  Future<VisitSummary> summaryOf(String visitUuid) async {
    final rows = await (await _ready()).rawQuery(
      '''SELECT result, COUNT(*) AS checks, COUNT(photo) AS photos,
          SUM(state NOT IN ('sent', 'in_review')) AS waiting
        FROM outbox WHERE visit_uuid = ? GROUP BY result''',
      [visitUuid],
    );
    int sum(String column) =>
        rows.fold(0, (sum, row) => sum + (row[column] as int));
    return VisitSummary(
      results: {
        for (final row in rows)
          CheckResult.of(row['result']): row['checks'] as int,
      },
      photos: sum('photos'),
      waiting: sum('waiting'),
    );
  }

  Future<Outbox> outboxOf(int userId) async {
    final database = await _ready();
    final states = {
      for (final row in await database.rawQuery(
        '''SELECT state, COUNT(*) AS checks FROM outbox
          WHERE user_id = ? GROUP BY state''',
        [userId],
      ))
        row['state']: row['checks'] as int,
    };
    final refused = await database.query(
      'outbox',
      where: "user_id = ? AND state = 'refused'",
      whereArgs: [userId],
      orderBy: 'id',
    );
    return Outbox(
      waiting: (states['draft'] ?? 0) + (states['waiting'] ?? 0),
      inReview: states['in_review'] ?? 0,
      refused: [
        for (final row in refused)
          RefusedCheck(
            uuid: row['uuid'] as String,
            label: _productIn(row).label,
            barcode: row['barcode'] as String?,
            reason: row['error'] as String,
          ),
      ],
    );
  }

  Future<void> retryRefused(int userId) async => (await _ready()).update(
    'outbox',
    {'state': 'waiting', 'error': null},
    where: "user_id = ? AND state = 'refused'",
    whereArgs: [userId],
  );

  /// Gives up a refused check; its photo goes at the next start.
  Future<void> forget(String uuid) async => (await _ready()).delete(
    'outbox',
    where: "uuid = ? AND state = 'refused'",
    whereArgs: [uuid],
  );

  Future<List<({ShopVisit visit, int version})>> visitsToSend(
    int userId,
  ) async => [
    for (final row in await (await _ready()).query(
      'visits',
      where: 'user_id = ? AND version > sent_version',
      whereArgs: [userId],
      orderBy: 'started_at',
    ))
      (visit: _visitIn(row), version: row['version'] as int),
  ];

  Future<void> visitSent(String uuid, int version) async =>
      (await _ready()).update(
        'visits',
        {'sent_version': version},
        where: 'uuid = ?',
        whereArgs: [uuid],
      );

  /// The oldest check that waits, after the one of that [id].
  Future<QueuedCheck?> nextCheck(int userId, {required int after}) async {
    final rows = await (await _ready()).query(
      'outbox',
      where: "user_id = ? AND state = 'waiting' AND id > ?",
      whereArgs: [userId, after],
      orderBy: 'id',
      limit: 1,
    );
    final row = rows.firstOrNull;
    if (row == null) return null;
    return (
      id: row['id'] as int,
      productId: row['product_id'] as int,
      body: jsonDecode(row['body'] as String) as Map<String, dynamic>,
      photo: _photoNamed(row['photo']),
    );
  }

  /// The server has it: [product] is how it has it now.
  Future<void> checkSent(
    QueuedCheck check, {
    required bool isInReview,
    Map<String, dynamic>? product,
  }) async {
    final database = await _ready();
    await database.transaction((write) async {
      await write.update(
        'outbox',
        {'state': isInReview ? 'in_review' : 'sent'},
        where: 'id = ?',
        whereArgs: [check.id],
      );
      if (product == null) return;
      await write.insert(
        'products',
        _rowOf(product),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      // One added here has its own number now
      if (check.productId < 0) {
        await write.update(
          'outbox',
          {'product_id': product['id']},
          where: 'product_id = ?',
          whereArgs: [check.productId],
        );
      }
    });
    final photo = check.photo;
    if (photo != null && photo.existsSync()) await photo.delete();
  }

  Future<void> checkRefused(QueuedCheck check, String reason) async =>
      (await _ready()).update(
        'outbox',
        {'state': 'refused', 'error': reason},
        where: 'id = ?',
        whereArgs: [check.id],
      );
}
