import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/like_helper.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/state_views.dart';
import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../repositories/product_repository.dart';
import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart';
import '../mypage/likes_provider.dart';

final _productDetailProvider =
    FutureProvider.family<ProductModel, int>((ref, id) async {
  return ref.watch(productRepositoryProvider).getProductDetail(id);
});

final _productReviewsProvider =
    FutureProvider.family<List<ReviewModel>, int>((ref, id) async {
  return ref.watch(productRepositoryProvider).getReviewsByProduct(id);
});

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  final _imageController = PageController();

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(_productDetailProvider(widget.productId));
    final reviewsAsync = ref.watch(_productReviewsProvider(widget.productId));
    final likedIds = ref.watch(likedProductIdsProvider);
    final isAuth = ref.watch(authProvider).isAuthenticated;

    return Scaffold(
      appBar: AppBar(
        title: const Text('작품 상세'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => context.push('/cart'),
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorStateView(
          message: '작품 정보를 불러올 수 없습니다.',
          onRetry: () => ref.invalidate(_productDetailProvider(widget.productId)),
        ),
        data: (product) {
          final isLiked = likedIds.contains(product.id) || product.likes;
          final hasDiscount =
              product.discountRate > 0 && product.discountPrice < product.price;
          final images = product.uploadFileNames.isNotEmpty
              ? product.uploadFileNames
              : <String>[];

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(_productDetailProvider(widget.productId));
                    ref.invalidate(_productReviewsProvider(widget.productId));
                  },
                  child: ListView(
                    children: [
                      // Gallery
                      SizedBox(
                        height: 360,
                        child: Stack(
                          children: [
                            images.isEmpty
                                ? const LuckyImage(fileName: null)
                                : PageView.builder(
                                    controller: _imageController,
                                    itemCount: images.length,
                                    itemBuilder: (_, idx) => LuckyImage(
                                      fileName: images[idx],
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                            if (images.length > 1)
                              Positioned(
                                bottom: 14,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: SmoothPageIndicator(
                                    controller: _imageController,
                                    count: images.length,
                                    effect: const WormEffect(
                                      dotHeight: 7,
                                      dotWidth: 7,
                                      activeDotColor: AppColors.primary,
                                      dotColor: Colors.white70,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (product.categoryAllName.isNotEmpty)
                              Text(
                                product.categoryAllName,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: AppColors.textMuted),
                              ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: [
                                if (product.isBestBadge)
                                  const _TagPill(
                                    text: 'BEST',
                                    bg: AppColors.badgeBestBg,
                                    fg: AppColors.badgeBestFg,
                                  ),
                                if (product.isNewBadge)
                                  const _TagPill(
                                    text: 'NEW',
                                    bg: AppColors.badgeNewBg,
                                    fg: AppColors.badgeNewFg,
                                  ),
                                if (product.isEventBadge)
                                  const _TagPill(
                                    text: 'EVENT',
                                    bg: AppColors.badgeEventBg,
                                    fg: AppColors.badgeEventFg,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded,
                                    color: AppColors.star, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  '${product.reviewAverage.toStringAsFixed(1)} (${product.reviewCount}개 리뷰)',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                Text(
                                  '재고 ${product.stockNumber}개',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(color: AppColors.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                if (hasDiscount) ...[
                                  Text(
                                    '${product.discountRate}%',
                                    style: const TextStyle(
                                      color: AppColors.badgeBestFg,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  formatPrice(product.effectivePrice),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (hasDiscount) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    formatPrice(product.price),
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      decoration: TextDecoration.lineThrough,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Shop Card
                            if (product.shopId != null)
                              Card(
                                child: ListTile(
                                  onTap: () =>
                                      context.push('/shop/${product.shopId}'),
                                  leading: CircleAvatar(
                                    radius: 22,
                                    backgroundColor: AppColors.primaryContainer,
                                    child: ClipOval(
                                      child: LuckyImage(
                                        fileName: product.shopImage,
                                        width: 44,
                                        height: 44,
                                        fallbackIcon: Icons.storefront_rounded,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    product.shopName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: const Text('작가 샵 구경하기'),
                                  trailing: const Icon(
                                      Icons.chevron_right_rounded),
                                ),
                              ),

                            const SizedBox(height: 20),
                            Text(
                              '작품 소개',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(height: 1.6),
                            ),

                            if (product.tagList.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: product.tagList
                                    .map(
                                      (tag) => ActionChip(
                                        label: Text('#${tag.name}'),
                                        onPressed: () => context.go(
                                            '/search?q=${Uri.encodeComponent(tag.name)}'),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],

                            const SizedBox(height: 24),
                            const Divider(),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Text(
                                  '작품 후기 (${product.reviewCount})',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: () {
                                    if (!isAuth) {
                                      context.push('/login');
                                      return;
                                    }
                                    context.push(
                                      '/review/add',
                                      extra: {
                                        'productId': product.id,
                                        'productName': product.name,
                                      },
                                    ).then((_) => ref.invalidate(
                                        _productReviewsProvider(
                                            widget.productId)));
                                  },
                                  icon: const Icon(Icons.rate_review_outlined,
                                      size: 16),
                                  label: const Text('리뷰 쓰기'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            reviewsAsync.when(
                              loading: () => const LinearProgressIndicator(),
                              error: (_, _) => const SizedBox.shrink(),
                              data: (reviews) {
                                if (reviews.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Text(
                                      '아직 등록된 후기가 없습니다.',
                                      style:
                                          TextStyle(color: AppColors.textMuted),
                                    ),
                                  );
                                }
                                return Column(
                                  children: reviews
                                      .map((r) => _ReviewItemTile(review: r))
                                      .toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom CTA Bar
              SafeArea(
                top: false,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: const Border(
                        top: BorderSide(color: AppColors.divider)),
                  ),
                  child: Row(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => toggleProductLikeWithAuth(
                                context, ref, product.id),
                            icon: Icon(
                              isLiked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isLiked ? AppColors.heart : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              _openOrderSheet(context, product, isBuyNow: false),
                          child: const Text('장바구니'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () =>
                              _openOrderSheet(context, product, isBuyNow: true),
                          child: const Text('바로 구매'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openOrderSheet(
    BuildContext context,
    ProductModel product, {
    required bool isBuyNow,
  }) {
    final isAuth = ref.read(authProvider).isAuthenticated;
    if (!isAuth) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('로그인 후 주문 및 장바구니 이용이 가능합니다.'),
          action: SnackBarAction(
            label: '로그인',
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      return;
    }

    int qty = 1;
    bool submitting = false;
    final maxQty = product.stockNumber > 0 ? product.stockNumber : 99;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text('수량 선택',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  IconButton.outlined(
                    onPressed: qty > 1
                        ? () => setSheetState(() => qty--)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 18),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      '$qty',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: qty < maxQty
                        ? () => setSheetState(() => qty++)
                        : null,
                    icon: const Icon(Icons.add_rounded, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text('총 상품금액',
                      style: TextStyle(color: AppColors.textSecondary)),
                  const Spacer(),
                  Text(
                    formatPrice(product.effectivePrice * qty),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (isBuyNow) {
                            Navigator.pop(sheetContext);
                            final tempItem = CartItemModel(
                              cartItemId: 0,
                              productId: product.id,
                              productName: product.name,
                              qty: qty,
                              price: product.price,
                              discountPrice: product.discountPrice,
                              discountRate: product.discountRate,
                              imageName: product.thumbnail,
                            );
                            context.push('/checkout', extra: [tempItem]);
                          } else {
                            setSheetState(() => submitting = true);
                            try {
                              await ref
                                  .read(cartProvider.notifier)
                                  .addItem(product.id, qty);
                              if (!context.mounted) return;
                              Navigator.pop(sheetContext);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('장바구니에 담았습니다.'),
                                  action: SnackBarAction(
                                    label: '장바구니 보기',
                                    onPressed: () => context.push('/cart'),
                                  ),
                                ),
                              );
                            } catch (_) {
                              setSheetState(() => submitting = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('장바구니 추가에 실패했습니다.')),
                                );
                              }
                            }
                          }
                        },
                  child: Text(
                    submitting
                        ? '처리 중...'
                        : (isBuyNow ? '주문서로 이동' : '장바구니에 담기'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.text, required this.bg, required this.fg});

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ReviewItemTile extends StatelessWidget {
  const _ReviewItemTile({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                child: ClipOval(
                  child: LuckyImage(
                    fileName: review.profileImage,
                    width: 32,
                    height: 32,
                    fallbackIcon: Icons.person_outline,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                review.nickname,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 8),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < review.rating.round()
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 14,
                    color: AppColors.star,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                formatDate(review.createdAt),
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.content, style: const TextStyle(height: 1.45)),
          if (review.imageName != null && review.imageName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            LuckyImage(
              fileName: review.imageName,
              width: 110,
              height: 110,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
          const SizedBox(height: 8),
          const Divider(),
        ],
      ),
    );
  }
}
