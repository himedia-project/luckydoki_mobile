import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/category/category_screen.dart';
import '../../features/community/community_add_screen.dart';
import '../../features/community/community_detail_screen.dart';
import '../../features/community/community_list_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/mypage/coupon_screen.dart';
import '../../features/mypage/likes_screen.dart';
import '../../features/mypage/my_review_screen.dart';
import '../../features/mypage/mypage_screen.dart';
import '../../features/mypage/notification_screen.dart';
import '../../features/mypage/order_list_screen.dart';
import '../../features/mypage/review_add_screen.dart';
import '../../features/mypage/seller_apply_screen.dart';
import '../../features/mypage/user_info_screen.dart';
import '../../features/order/order_checkout_screen.dart';
import '../../features/product/product_detail_screen.dart';
import '../../features/product/product_list_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/shop/shop_detail_screen.dart';
import '../../models/cart_item_model.dart';
import '../widgets/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/category',
                builder: (_, state) {
                  final subId = int.tryParse(
                      state.uri.queryParameters['subId'] ?? '');
                  return CategoryScreen(initialSubCategoryId: subId);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (_, state) => SearchScreen(
                  initialKeyword: state.uri.queryParameters['q'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/community',
                builder: (_, _) => const CommunityListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mypage',
                builder: (_, _) => const MyPageScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/product/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return ProductDetailScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/products/popular',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) =>
            const ProductListScreen(mode: ProductListMode.popular),
      ),
      GoRoute(
        path: '/products/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) =>
            const ProductListScreen(mode: ProductListMode.newest),
      ),
      GoRoute(
        path: '/ai-suggest',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) =>
            const ProductListScreen(mode: ProductListMode.recommend),
      ),
      GoRoute(
        path: '/shop/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return ShopDetailScreen(shopId: id);
        },
      ),
      GoRoute(
        path: '/cart',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) {
          final items = state.extra is List<CartItemModel>
              ? state.extra as List<CartItemModel>
              : const <CartItemModel>[];
          return OrderCheckoutScreen(items: items);
        },
      ),
      GoRoute(
        path: '/orders',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const OrderListScreen(),
      ),
      GoRoute(
        path: '/coupons',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const CouponScreen(),
      ),
      GoRoute(
        path: '/likes',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const LikesScreen(),
      ),
      GoRoute(
        path: '/my-reviews',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const MyReviewScreen(),
      ),
      GoRoute(
        path: '/review/add',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) {
          final map = state.extra is Map
              ? Map<String, dynamic>.from(state.extra as Map)
              : <String, dynamic>{};
          return ReviewAddScreen(
            productId: (map['productId'] as int?) ?? 0,
            productName: map['productName']?.toString() ?? '작품',
          );
        },
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const NotificationScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const UserInfoScreen(),
      ),
      GoRoute(
        path: '/seller-apply',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const SellerApplyScreen(),
      ),
      GoRoute(
        path: '/community/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const CommunityAddScreen(),
      ),
      GoRoute(
        path: '/community/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          return CommunityDetailScreen(communityId: id);
        },
      ),
    ],
  );
});
