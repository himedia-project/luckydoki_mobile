import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../models/cart_item_model.dart';
import '../../models/coupon_model.dart';
import '../../models/order_model.dart';

final cartOrderRepositoryProvider = Provider<CartOrderRepository>((ref) {
  return CartOrderRepository(ref.watch(dioProvider));
});

class CartOrderRepository {
  CartOrderRepository(this._dio);
  final Dio _dio;

  Future<List<CartItemModel>> getCartItems() async {
    final res = await _dio.get<List<dynamic>>('/cart/item/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> addCartItem(int productId, int qty) async {
    await _dio.post('/cart/item', data: {'productId': productId, 'qty': qty});
  }

  Future<void> changeQty(int cartItemId, int qty) async {
    await _dio.post('/cart/item/$cartItemId/qty', data: {'qty': qty});
  }

  Future<void> deleteCartItem(int cartItemId) async {
    await _dio.delete('/cart/item/$cartItemId');
  }

  Future<void> deleteSelected(List<int> cartItemIds) async {
    await _dio.delete(
      '/cart/item/list',
      data: {'cartItemIdList': cartItemIds},
    );
  }

  Future<List<OrderModel>> getOrders() async {
    final res = await _dio.get<List<dynamic>>('/order/hist/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<dynamic> createOrder({
    int? couponId,
    required List<Map<String, int>> cartItems,
  }) async {
    final res = await _dio.post(
      '/order',
      data: {
        'couponId': ?couponId,
        'cartItems': cartItems,
      },
    );
    return res.data;
  }

  Future<void> cancelOrder(int orderId) async {
    await _dio.post('/order/$orderId/cancel');
  }

  Future<List<CouponModel>> getCoupons() async {
    final res = await _dio.get<List<dynamic>>('/member/coupon/list');
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => CouponModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> registerCoupon(String code) async {
    await _dio.post('/coupon/register', data: {'code': code});
  }
}
