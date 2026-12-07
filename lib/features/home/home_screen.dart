import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/like_helper.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/state_views.dart';
import '../../models/category_model.dart';
import '../../models/event_model.dart';
import '../../models/product_model.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/home_repository.dart';
import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart';
import '../mypage/likes_provider.dart';
import '../mypage/notification_provider.dart';

final _eventsProvider = FutureProvider<List<EventModel>>((ref) async {
  return ref.watch(homeRepositoryProvider).getEvents();
});

final _allProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  return ref.watch(homeRepositoryProvider).getProducts();
});

final _recommendProductsProvider =
    FutureProvider<List<ProductModel>>((ref) async {
  return ref.watch(homeRepositoryProvider).getRecommendProducts();
});

final _recentProductsProvider =
    FutureProvider<List<ProductModel>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated) return const [];
  return ref.watch(homeRepositoryProvider).getRecentlyViewedProducts();
});

final _quickSubCategoriesProvider =
    FutureProvider<List<CategoryModel>>((ref) async {
  final catRepo = ref.watch(categoryRepositoryProvider);
  final mains = await catRepo.getMainCategories();
  final List<CategoryModel> withLogos = [];
  for (final m in mains) {
    final subs = await catRepo.getSubCategories(m.categoryId);
    for (final s in subs) {
      if (s.logo != null && s.logo!.isNotEmpty) {
        withLogos.add(s);
      }
    }
  }
  return withLogos;
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _bannerController = PageController(viewportFraction: 0.92);
  Timer? _autoSlideTimer;
  int _bannerCount = 0;

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerController.hasClients || _bannerCount <= 1) {
        return;
      }
      final nextPage =
          ((_bannerController.page?.round() ?? 0) + 1) % _bannerCount;
      _bannerController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _refreshAll() async {
    ref.invalidate(_eventsProvider);
    ref.invalidate(_allProductsProvider);
    ref.invalidate(_recommendProductsProvider);
    ref.invalidate(_recentProductsProvider);
    ref.invalidate(_quickSubCategoriesProvider);
    await Future.wait([
      ref.read(_eventsProvider.future).catchError((_) => <EventModel>[]),
      ref.read(_allProductsProvider.future).catchError((_) => <ProductModel>[]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(_eventsProvider);
    final productsAsync = ref.watch(_allProductsProvider);
    final recommendAsync = ref.watch(_recommendProductsProvider);
    final recentAsync = ref.watch(_recentProductsProvider);
    final quickCatsAsync = ref.watch(_quickSubCategoriesProvider);
    final likedIds = ref.watch(likedProductIdsProvider);
    final cartCount = ref.watch(cartCountProvider);
    final notiCount = ref.watch(notificationCountProvider);
    final isAuth = ref.watch(authProvider).isAuthenticated;

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refreshAll,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              floating: true,
              titleSpacing: 16,
              title: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'L',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'LuckyDoki',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      letterSpacing: -0.4,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: '검색',
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () => context.go('/search'),
                ),
                IconButton(
                  tooltip: '알림',
                  icon: Badge(
                    isLabelVisible: isAuth && notiCount > 0,
                    label: Text('$notiCount'),
                    backgroundColor: AppColors.primaryDark,
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
                  onPressed: () => context.push('/notifications'),
                ),
                IconButton(
                  tooltip: '장바구니',
                  icon: Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    backgroundColor: AppColors.heart,
                    child: const Icon(Icons.shopping_bag_outlined),
                  ),
                  onPressed: () => context.push('/cart'),
                ),
                const SizedBox(width: 4),
              ],
            ),

            // Event Banner Carousel
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: eventsAsync.when(
                  loading: () => const BannerShimmer(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (events) {
                    if (events.isEmpty) return const SizedBox.shrink();
                    _bannerCount = events.length;
                    return Column(
                      children: [
                        SizedBox(
                          height: 186,
                          child: PageView.builder(
                            controller: _bannerController,
                            itemCount: events.length,
                            itemBuilder: (context, index) {
                              final event = events[index];
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 5),
                                child: GestureDetector(
                                  onTap: () => _showEventSheet(context, event),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      LuckyImage(
                                        fileName: event.image,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black
                                                  .withValues(alpha: 0.65),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        left: 16,
                                        right: 16,
                                        bottom: 14,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: const Text(
                                                'EVENT',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              event.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            if (event.startAt != null)
                                              Text(
                                                '${formatDate(event.startAt)} ~ ${formatDate(event.endAt)}',
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.85),
                                                  fontSize: 12,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        SmoothPageIndicator(
                          controller: _bannerController,
                          count: events.length,
                          effect: const ExpandingDotsEffect(
                            activeDotColor: AppColors.primary,
                            dotColor: Color(0xFFD9D9D9),
                            dotHeight: 6,
                            dotWidth: 6,
                            expansionFactor: 3,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // Quick Navigation Row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 6),
                child: SizedBox(
                  height: 92,
                  child: quickCatsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => _QuickShortcutsRow(
                      categories: const [],
                      onCategoryTap: (_) => context.go('/category'),
                    ),
                    data: (cats) => _QuickShortcutsRow(
                      categories: cats,
                      onCategoryTap: (cat) => context.go(
                        '/category?subId=${cat.categoryId}',
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // AI Recommended Products
            SliverToBoxAdapter(
              child: _ProductSectionHeader(
                title: 'AI 맞춤 추천 작품',
                subtitle: '취향에 딱 맞는 핸드메이드',
                onMore: () => context.push('/ai-suggest'),
              ),
            ),
            SliverToBoxAdapter(
              child: recommendAsync.when(
                loading: () => const HorizontalProductShimmer(),
                error: (_, _) => const SizedBox.shrink(),
                data: (items) => _HorizontalProductRow(
                  products: items.take(12).toList(),
                  likedIds: likedIds,
                ),
              ),
            ),

            // All Products -> Best, New, Big Discount
            ...productsAsync.when(
              loading: () => const [
                SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverToBoxAdapter(child: HorizontalProductShimmer()),
              ],
              error: (err, _) => [
                SliverToBoxAdapter(
                  child: ErrorStateView(
                    message: '상품 목록을 불러오지 못했습니다.',
                    onRetry: _refreshAll,
                  ),
                ),
              ],
              data: (all) {
                final best = all.where((p) => p.isBestBadge).take(12).toList();
                final newest = all.where((p) => p.isNewBadge).take(12).toList();
                final sale50 =
                    all.where((p) => p.discountRate >= 50).take(12).toList();

                return [
                  if (best.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: _ProductSectionHeader(
                        title: '지금 뜨는 BEST 작품',
                        onMore: () => context.push('/products/popular'),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _HorizontalProductRow(
                        products: best,
                        likedIds: likedIds,
                      ),
                    ),
                  ],
                  if (newest.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: _ProductSectionHeader(
                        title: '따끈한 NEW 신작',
                        onMore: () => context.push('/products/new'),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _HorizontalProductRow(
                        products: newest,
                        likedIds: likedIds,
                      ),
                    ),
                  ],
                  if (sale50.isNotEmpty) ...[
                    const SliverToBoxAdapter(
                      child: _ProductSectionHeader(
                        title: '50% 이상 대폭 할인',
                        subtitle: '놓치기 아까운 특가 찬스',
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _HorizontalProductRow(
                        products: sale50,
                        likedIds: likedIds,
                      ),
                    ),
                  ],
                ];
              },
            ),

            // Recently Viewed (if authenticated & non-empty)
            if (isAuth)
              SliverToBoxAdapter(
                child: recentAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (items) {
                    if (items.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _ProductSectionHeader(title: '최근 본 작품'),
                        _HorizontalProductRow(
                          products: items.take(10).toList(),
                          likedIds: likedIds,
                        ),
                      ],
                    );
                  },
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }

  void _showEventSheet(BuildContext context, EventModel event) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: LuckyImage(
                fileName: event.image,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              event.title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (event.startAt != null) ...[
              const SizedBox(height: 6),
              Text(
                '기간: ${formatDate(event.startAt)} ~ ${formatDate(event.endAt)}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.primaryDark),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              event.content,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('닫기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickShortcutsRow extends StatelessWidget {
  const _QuickShortcutsRow({
    required this.categories,
    required this.onCategoryTap,
  });

  final List<CategoryModel> categories;
  final void Function(CategoryModel) onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final shortcuts = <_ShortcutItem>[
      _ShortcutItem(
        label: 'AI 추천',
        icon: Icons.auto_awesome_rounded,
        bgColor: AppColors.primaryContainer,
        iconColor: AppColors.primaryDark,
        onTap: () => context.push('/ai-suggest'),
      ),
      _ShortcutItem(
        label: '인기작품',
        icon: Icons.local_fire_department_rounded,
        bgColor: AppColors.badgeBestBg,
        iconColor: AppColors.badgeBestFg,
        onTap: () => context.push('/products/popular'),
      ),
      _ShortcutItem(
        label: '신작',
        icon: Icons.new_releases_rounded,
        bgColor: AppColors.badgeEventBg,
        iconColor: AppColors.badgeEventFg,
        onTap: () => context.push('/products/new'),
      ),
      for (final c in categories)
        _ShortcutItem(
          label: c.name,
          imageFile: c.logo,
          onTap: () => onCategoryTap(c),
        ),
    ];

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: shortcuts.length,
      separatorBuilder: (_, _) => const SizedBox(width: 14),
      itemBuilder: (context, index) {
        final item = shortcuts[index];
        return GestureDetector(
          onTap: item.onTap,
          child: SizedBox(
            width: 64,
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: item.bgColor ??
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.divider.withValues(alpha: 0.7),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: item.imageFile != null
                      ? LuckyImage(fileName: item.imageFile, fit: BoxFit.cover)
                      : Icon(
                          item.icon ?? Icons.category_rounded,
                          color: item.iconColor ?? AppColors.primaryDark,
                          size: 26,
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShortcutItem {
  const _ShortcutItem({
    required this.label,
    this.icon,
    this.imageFile,
    this.bgColor,
    this.iconColor,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final String? imageFile;
  final Color? bgColor;
  final Color? iconColor;
  final VoidCallback onTap;
}

class _ProductSectionHeader extends StatelessWidget {
  const _ProductSectionHeader({
    required this.title,
    this.subtitle,
    this.onMore,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
              ],
            ),
          ),
          if (onMore != null)
            TextButton(
              onPressed: onMore,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('더보기', style: TextStyle(fontSize: 13)),
                  Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HorizontalProductRow extends ConsumerWidget {
  const _HorizontalProductRow({
    required this.products,
    required this.likedIds,
  });

  final List<ProductModel> products;
  final Set<int> likedIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          '표시할 상품이 없습니다.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return SizedBox(
      height: 298,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          final isLiked = likedIds.contains(product.id) || product.likes;
          return ProductCard(
            width: 148,
            product: product,
            isLiked: isLiked,
            onTap: () => context.push('/product/${product.id}'),
            onToggleLike: () =>
                toggleProductLikeWithAuth(context, ref, product.id),
          );
        },
      ),
    );
  }
}
