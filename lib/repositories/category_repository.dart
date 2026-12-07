import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(dioProvider));
});

class CategoryRepository {
  CategoryRepository(this._dio);
  final Dio _dio;

  Future<List<CategoryModel>> getMainCategories() async {
    final res = await _dio.get<List<dynamic>>('/category/main/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<CategoryModel>> getSubCategories(int mainCategoryId) async {
    final res =
        await _dio.get<List<dynamic>>('/category/$mainCategoryId/sub/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<CategoryModel>> getChildCategories(int subCategoryId) async {
    final res =
        await _dio.get<List<dynamic>>('/category/$subCategoryId/child/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<ProductModel>> getProductsByCategory(int categoryId) async {
    final res =
        await _dio.get<List<dynamic>>('/category/$categoryId/product/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
