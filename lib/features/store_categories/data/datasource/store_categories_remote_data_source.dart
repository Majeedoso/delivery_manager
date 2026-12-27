import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:dio/dio.dart';

abstract class BaseStoreCategoriesRemoteDataSource {
  Future<List<StoreCategoryModel>> getCategories();

  Future<List<StoreCategoryModel>> saveCategory(StoreCategoryDraft draft);

  Future<List<StoreCategoryModel>> orderCategories(List<int> ids);

  Future<List<StoreCategoryModel>> deleteCategory(int id);
}

/// The categories of the shops' products on the server's
/// `/manager/store-categories`, whose every answer gives them all.
class StoreCategoriesRemoteDataSource
    implements BaseStoreCategoriesRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  StoreCategoriesRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<List<StoreCategoryModel>> getCategories() => _all(
    'get the categories',
    () => dio.get(ApiConstance.managerStoreCategoriesPath),
  );

  @override
  Future<List<StoreCategoryModel>> saveCategory(StoreCategoryDraft draft) {
    final id = draft.id;
    final fields = {
      'name_ar': draft.nameAr,
      'name_fr': draft.nameFr,
      'name_en': draft.nameEn,
      'kind_ids': draft.kindIds,
    };
    return _all(
      'save category ${id ?? 'new'}',
      () => id == null
          ? dio.post(ApiConstance.managerStoreCategoriesPath, data: fields)
          : dio.put(ApiConstance.managerStoreCategoryPath(id), data: fields),
    );
  }

  @override
  Future<List<StoreCategoryModel>> orderCategories(List<int> ids) => _all(
    'order the categories',
    () => dio.put(
      ApiConstance.managerStoreCategoriesOrderPath,
      data: {'ids': ids},
    ),
  );

  @override
  Future<List<StoreCategoryModel>> deleteCategory(int id) => _all(
    'delete category $id',
    () => dio.delete(ApiConstance.managerStoreCategoryPath(id)),
  );

  /// The list an answer carries, or what a failed request tells the manager:
  /// the server's reason, or that the network failed ([requestFailureOf]).
  Future<List<StoreCategoryModel>> _all(
    String request,
    Future<Response> Function() send,
  ) async {
    try {
      final response = await send();
      return [
        for (final category in response.data['data']['categories'] as List)
          StoreCategoryModel.fromJson(category as Map<String, dynamic>),
      ];
    } catch (error) {
      _logger.error(
        'StoreCategoriesRemoteDataSource: $request failed',
        error: error,
      );
      throw requestFailureOf(error);
    }
  }
}
