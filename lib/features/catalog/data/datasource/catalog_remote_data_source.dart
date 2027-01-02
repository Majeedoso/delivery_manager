import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/catalog/data/models/catalog_product_model.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:dio/dio.dart';

abstract class BaseCatalogRemoteDataSource {
  Future<CatalogPageModel> getProducts(CatalogQuery query);

  Future<CatalogProductModel> saveProduct(CatalogDraft draft);
}

/// The shops' catalog on the server's `/manager/catalog-products`.
class CatalogRemoteDataSource implements BaseCatalogRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  CatalogRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<CatalogPageModel> getProducts(CatalogQuery query) async {
    try {
      final response = await dio.get(
        ApiConstance.managerCatalogPath,
        queryParameters: {
          'page': query.page,
          'per_page': 10,
          if (query.search.isNotEmpty) 'search': query.search,
          if (query.status != ProductStatus.verified)
            'status': query.status?.key ?? 'all',
          'missing': ?query.missing?.name,
          'source': ?query.source,
          if (query.categoryId case final id?)
            'store_category_id': id == CatalogQuery.withoutCategory
                ? 'none'
                : id,
          'kind_id': ?query.kindId,
        },
      );
      return CatalogPageModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (error) {
      throw _failure(error, 'get the catalog');
    }
  }

  @override
  Future<CatalogProductModel> saveProduct(CatalogDraft draft) async {
    final id = draft.shown?.id;
    final photo = draft.photo;
    final path = id == null
        ? ApiConstance.managerCatalogPath
        : ApiConstance.managerCatalogProductPath(id);
    final fields = <String, dynamic>{
      'status': draft.status.key,
      'removal': ?draft.removal?.key,
      'name': draft.name,
      'brand': draft.brand,
      'size': draft.size,
      'name_ar': draft.nameAr,
      'unit': draft.unit.name,
      'weight_grams': draft.weightGrams ?? '',
      'barcode': draft.barcode,
      'store_category_id': draft.storeCategoryId ?? '',
      if (draft.withoutPhoto) 'image': '',
      if (draft.shown case final shown?)
        'seen': CatalogProductModel.seen(shown),
    };
    try {
      final Response response;
      if (photo == null) {
        response = id == null
            ? await dio.post(path, data: fields)
            : await dio.put(path, data: fields);
      } else {
        // PHP reads a form's file from a POST only
        if (id != null) fields['_method'] = 'PUT';
        response = await dio.post(
          path,
          data: FormData.fromMap({
            ...fields,
            'image': await MultipartFile.fromFile(
              photo.path,
              filename: photo.uri.pathSegments.last,
            ),
          }),
          // A form is read once: RetryInterceptor builds it again from this
          options: Options(
            extra: {
              'originalData': {...fields, 'image': photo},
            },
          ),
        );
      }
      return CatalogProductModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (error) {
      throw _failure(error, 'save product ${id ?? 'new'}');
    }
  }

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Exception _failure(Object error, String request) {
    _logger.error('CatalogRemoteDataSource: $request failed', error: error);
    return requestFailureOf(error);
  }
}
