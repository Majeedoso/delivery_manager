import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:dio/dio.dart';

abstract class BaseKindsRemoteDataSource {
  Future<List<KindModel>> getKinds();

  Future<List<KindModel>> saveKind(KindDraft draft);

  Future<List<KindModel>> orderKinds(List<int> ids);

  Future<void> setPlaceKind({required int restaurantId, required int kindId});
}

/// The kinds of places on the server's `/manager/kinds`, whose every answer
/// gives them all.
class KindsRemoteDataSource implements BaseKindsRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  KindsRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<List<KindModel>> getKinds() => _guard(
    'get the kinds',
    () async => _kinds(await dio.get(ApiConstance.managerKindsPath)),
  );

  @override
  Future<List<KindModel>> saveKind(KindDraft draft) {
    final id = draft.id;
    final picture = draft.picture;
    final path = id == null
        ? ApiConstance.managerKindsPath
        : ApiConstance.managerKindPath(id);
    final fields = <String, dynamic>{
      'name_ar': ?draft.nameAr,
      'name_fr': ?draft.nameFr,
      'name_en': ?draft.nameEn,
      if (draft.isStore case final isStore?)
        'store_type': isStore ? 'store' : 'restaurant',
      // (the server refuses the word "false" in a form)
      if (draft.isActive case final isActive?) 'is_active': isActive ? 1 : 0,
    };
    return _guard('save kind ${id ?? 'new'}', () async {
      if (picture == null) {
        return _kinds(
          id == null
              ? await dio.post(path, data: fields)
              : await dio.put(path, data: fields),
        );
      }
      // PHP reads a form's file from a POST only
      if (id != null) fields['_method'] = 'PUT';
      return _kinds(
        await dio.post(
          path,
          data: FormData.fromMap({
            ...fields,
            'image': await MultipartFile.fromFile(
              picture.path,
              filename: picture.uri.pathSegments.last,
            ),
          }),
          // A form is read once: RetryInterceptor builds it again from this
          options: Options(
            extra: {
              'originalData': {...fields, 'image': picture},
            },
          ),
        ),
      );
    });
  }

  @override
  Future<List<KindModel>> orderKinds(List<int> ids) => _guard(
    'order the kinds',
    () async => _kinds(
      await dio.put(ApiConstance.managerKindsOrderPath, data: {'ids': ids}),
    ),
  );

  @override
  Future<void> setPlaceKind({
    required int restaurantId,
    required int kindId,
  }) => _guard(
    'set the kind of restaurant $restaurantId',
    () => dio.put(
      ApiConstance.managerRestaurantKindPath(restaurantId),
      data: {'kind_id': kindId},
    ),
  );

  static List<KindModel> _kinds(Response response) => [
    for (final kind in response.data['data']['kinds'] as List)
      KindModel.fromJson(kind as Map<String, dynamic>),
  ];

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Future<T> _guard<T>(String request, Future<T> Function() send) async {
    try {
      return await send();
    } catch (error) {
      _logger.error('KindsRemoteDataSource: $request failed', error: error);
      throw requestFailureOf(error);
    }
  }
}
