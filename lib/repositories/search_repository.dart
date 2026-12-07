import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../models/community_model.dart';
import '../../models/product_model.dart';

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(dioProvider));
});

class SearchRepository {
  SearchRepository(this._dio);
  final Dio _dio;

  Future<List<ProductModel>> searchProducts(String keyword) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        '/search/products',
        queryParameters: {'keyword': keyword},
      );
      return (res.data ?? [])
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      // Fallback to SQL product search if Elasticsearch yields an error.
      final res = await _dio.get<List<dynamic>>(
        '/product/list',
        queryParameters: {'searchKeyword': keyword},
      );
      return (res.data ?? [])
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  Future<List<CommunityModel>> searchCommunities(String keyword) async {
    final res = await _dio.get<List<dynamic>>(
      '/search/communities',
      queryParameters: {'keyword': keyword},
    );
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => CommunityModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<String>> getPopularKeywords({int limit = 8}) async {
    final res = await _dio.get<List<dynamic>>(
      '/search/popular-keywords',
      queryParameters: {'limit': limit},
    );
    return (res.data ?? [])
        .map((e) => e?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
