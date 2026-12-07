import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../models/community_model.dart';
import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../models/shop_model.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(dioProvider));
});

class ProductRepository {
  ProductRepository(this._dio);
  final Dio _dio;

  Future<ProductModel> getProductDetail(int productId) async {
    final res =
        await _dio.get<Map<String, dynamic>>('/product/$productId/detail');
    return ProductModel.fromJson(res.data ?? {});
  }

  Future<List<ReviewModel>> getReviewsByProduct(int productId) async {
    final res = await _dio.get<List<dynamic>>('/review/list/$productId');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<ReviewModel>> getMyReviews() async {
    final res = await _dio.get<List<dynamic>>('/review/member/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> createReview({
    required int productId,
    required double rating,
    required String content,
    String? imagePath,
  }) async {
    final formData = FormData.fromMap({
      'productId': productId,
      'rating': rating,
      'content': content,
      if (imagePath != null && imagePath.isNotEmpty)
        'image': await MultipartFile.fromFile(imagePath),
    });
    await _dio.post('/review', data: formData);
  }

  Future<ShopModel> getShopInfo(int shopId) async {
    final res = await _dio.get<Map<String, dynamic>>('/shop/$shopId');
    return ShopModel.fromJson(res.data ?? {});
  }

  Future<List<ProductModel>> getShopProducts(int shopId) async {
    final res = await _dio.get<List<dynamic>>('/shop/$shopId/product/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<CommunityModel>> getShopCommunities(int shopId) async {
    final res = await _dio.get<List<dynamic>>('/shop/$shopId/community/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => CommunityModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
