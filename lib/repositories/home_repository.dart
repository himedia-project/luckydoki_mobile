import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../models/event_model.dart';
import '../../models/product_model.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(dioProvider));
});

class HomeRepository {
  HomeRepository(this._dio);
  final Dio _dio;

  Future<List<EventModel>> getEvents() async {
    final res = await _dio.get<List<dynamic>>('/event/list');
    final list = res.data ?? [];
    return list
        .whereType<Map>()
        .map((e) => EventModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<ProductModel>> getProducts({
    String searchKeyword = '',
    String tagIdList = '',
    String excludeIdList = '',
  }) async {
    final res = await _dio.get<List<dynamic>>(
      '/product/list',
      queryParameters: {
        if (searchKeyword.isNotEmpty) 'searchKeyword': searchKeyword,
        if (tagIdList.isNotEmpty) 'tagIdList': tagIdList,
        if (excludeIdList.isNotEmpty) 'excludeIdList': excludeIdList,
      },
    );
    final list = res.data ?? [];
    return list
        .whereType<Map>()
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<ProductModel>> getRecommendProducts() async {
    final res = await _dio.get<List<dynamic>>('/product/recommend/list');
    final list = res.data ?? [];
    return list
        .whereType<Map>()
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<ProductModel>> getRecentlyViewedProducts() async {
    final res = await _dio.get<List<dynamic>>('/product/recently-viewed/list');
    final list = res.data ?? [];
    return list
        .whereType<Map>()
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
