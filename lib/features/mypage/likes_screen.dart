import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/state_views.dart';
import '../../models/like_models.dart';
import '../../repositories/likes_notification_repository.dart';
import 'likes_provider.dart';

final _likedProductsProvider =
    FutureProvider<List<LikedProductModel>>((ref) async {
  return ref.watch(likesNotificationRepositoryProvider).getLikedProducts();
});

final _likedShopsProvider = FutureProvider<List<LikedShopModel>>((ref) async {
  return ref.watch(likesNotificationRepositoryProvider).getLikedShops();
});

class LikesScreen extends ConsumerWidget {
  const LikesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(_likedProductsProvider);
    final shopsAsync = ref.watch(_likedShopsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('찜 목록'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '찜한 작품'),
              Tab(text: '찜한 작가/샵'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ErrorStateView(
                message: '찜한 작품을 불러오지 못했습니다.',
                onRetry: () => ref.invalidate(_likedProductsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.favorite_border_rounded,
                    title: '찜한 작품이 없습니다.',
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.54,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, idx) {
                    final item = items[idx];
                    return ProductCard(
                      product: item.toProductModel(),
                      isLiked: true,
                      onTap: () => context.push('/product/${item.productId}'),
                      onToggleLike: () async {
                        await ref
                            .read(likedProductIdsProvider.notifier)
                            .toggle(item.productId);
                        ref.invalidate(_likedProductsProvider);
                      },
                    );
                  },
                );
              },
            ),
            shopsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ErrorStateView(
                message: '찜한 샵을 불러오지 못했습니다.',
                onRetry: () => ref.invalidate(_likedShopsProvider),
              ),
              data: (shops) {
                if (shops.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.storefront_outlined,
                    title: '찜한 작가가 없습니다.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: shops.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final s = shops[idx];
                    return Card(
                      child: ListTile(
                        onTap: () => context.push('/shop/${s.shopId}'),
                        leading: CircleAvatar(
                          radius: 24,
                          child: ClipOval(
                            child: LuckyImage(
                              fileName: s.shopImageUrl,
                              width: 48,
                              height: 48,
                              fallbackIcon: Icons.storefront_rounded,
                            ),
                          ),
                        ),
                        title: Text(
                          s.sellerNickname,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(s.sellerEmail),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.favorite_rounded,
                            color: AppColors.heart,
                          ),
                          onPressed: () async {
                            await ref
                                .read(likesNotificationRepositoryProvider)
                                .toggleShopLike(s.shopId);
                            ref.invalidate(_likedShopsProvider);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
