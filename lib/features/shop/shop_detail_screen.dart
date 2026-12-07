import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/like_helper.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/state_views.dart';
import '../../models/community_model.dart';
import '../../models/product_model.dart';
import '../../models/shop_model.dart';
import '../../repositories/likes_notification_repository.dart';
import '../../repositories/product_repository.dart';
import '../auth/auth_provider.dart';
import '../mypage/likes_provider.dart';

class ShopDetailScreen extends ConsumerStatefulWidget {
  const ShopDetailScreen({super.key, required this.shopId});

  final int shopId;

  @override
  ConsumerState<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends ConsumerState<ShopDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  ShopModel? _shop;
  List<ProductModel> _products = [];
  List<CommunityModel> _communities = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(productRepositoryProvider);
      final results = await Future.wait([
        repo.getShopInfo(widget.shopId),
        repo.getShopProducts(widget.shopId),
        repo.getShopCommunities(widget.shopId),
      ]);
      if (!mounted) return;
      setState(() {
        _shop = results[0] as ShopModel;
        _products = results[1] as List<ProductModel>;
        _communities = results[2] as List<CommunityModel>;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '작가 샵 정보를 불러오지 못했습니다.';
        });
      }
    }
  }

  Future<void> _toggleShopLike() async {
    if (!ref.read(authProvider).isAuthenticated) {
      context.push('/login');
      return;
    }
    final current = _shop;
    if (current == null) return;
    setState(() => _shop = current.copyWith(likes: !current.likes));
    try {
      await ref
          .read(likesNotificationRepositoryProvider)
          .toggleShopLike(widget.shopId);
    } catch (_) {
      if (mounted) setState(() => _shop = current);
    }
  }

  @override
  Widget build(BuildContext context) {
    final likedIds = ref.watch(likedProductIdsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(_shop?.nickName ?? '작가 샵')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _shop == null
              ? ErrorStateView(
                  message: _error ?? '샵을 찾을 수 없습니다.',
                  onRetry: _load,
                )
              : Column(
                  children: [
                    // Shop header card
                    Container(
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.surface,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: AppColors.primaryContainer,
                            child: ClipOval(
                              child: LuckyImage(
                                fileName: _shop!.image,
                                width: 64,
                                height: 64,
                                fallbackIcon: Icons.storefront_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _shop!.nickName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _shop!.introduction,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: _toggleShopLike,
                            icon: Icon(
                              _shop!.likes
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: _shop!.likes ? AppColors.heart : null,
                            ),
                            label: Text(_shop!.likes ? '찜중' : '찜하기'),
                          ),
                        ],
                      ),
                    ),
                    TabBar(
                      controller: _tabController,
                      tabs: [
                        Tab(text: '판매 작품 (${_products.length})'),
                        Tab(text: '커뮤니티 (${_communities.length})'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _products.isEmpty
                              ? const EmptyStateView(
                                  icon: Icons.inventory_2_outlined,
                                  title: '등록된 작품이 없습니다.',
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.54,
                                  ),
                                  itemCount: _products.length,
                                  itemBuilder: (context, idx) {
                                    final p = _products[idx];
                                    return ProductCard(
                                      product: p,
                                      isLiked:
                                          likedIds.contains(p.id) || p.likes,
                                      onTap: () =>
                                          context.push('/product/${p.id}'),
                                      onToggleLike: () =>
                                          toggleProductLikeWithAuth(
                                              context, ref, p.id),
                                    );
                                  },
                                ),
                          _communities.isEmpty
                              ? const EmptyStateView(
                                  icon: Icons.forum_outlined,
                                  title: '작성한 커뮤니티 글이 없습니다.',
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: _communities.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, idx) {
                                    final c = _communities[idx];
                                    return Card(
                                      child: ListTile(
                                        onTap: () =>
                                            context.push('/community/${c.id}'),
                                        title: Text(
                                          c.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700),
                                        ),
                                        subtitle: Text(
                                          '${formatDate(c.createdAt)} · ${c.content}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
