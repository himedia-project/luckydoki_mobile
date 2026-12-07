import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../models/like_models.dart';
import '../../models/notification_model.dart';

final likesNotificationRepositoryProvider =
    Provider<LikesNotificationRepository>((ref) {
  return LikesNotificationRepository(ref.watch(dioProvider));
});

class LikesNotificationRepository {
  LikesNotificationRepository(this._dio);
  final Dio _dio;

  Future<void> toggleProductLike(int productId) async {
    await _dio.post('/likes/product', data: {'productId': productId});
  }

  Future<void> toggleShopLike(int shopId) async {
    await _dio.post('/likes/shop', data: {'shopId': shopId});
  }

  Future<List<LikedProductModel>> getLikedProducts() async {
    final res = await _dio.get<List<dynamic>>('/likes/product/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => LikedProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<LikedShopModel>> getLikedShops() async {
    final res = await _dio.get<List<dynamic>>('/likes/shop/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => LikedShopModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<NotificationModel>> getNotifications() async {
    final res = await _dio.get<List<dynamic>>('/notification/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
