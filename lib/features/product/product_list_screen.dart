import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/like_helper.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/state_views.dart';
import '../../models/product_model.dart';
import '../../repositories/home_repository.dart';
import '../mypage/likes_provider.dart';

enum ProductListMode { popular, newest, recommend }

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key, required this.mode});

  final ProductListMode mode;

  String get _title {
    switch (mode) {
      case ProductListMode.popular:
        return '인기 BEST 작품';
      case ProductListMode.newest:
        return '따끈한 NEW 신작';
      case ProductListMode.recommend:
        return 'AI 맞춤 추천 작품';
    }
  }

  Future<List<ProductModel>> _fetch(HomeRepository repo) async {
    if (mode == ProductListMode.recommend) {
      return repo.getRecommendProducts();
    }
    final all = await repo.getProducts();
    if (mode == ProductListMode.popular) {
      final filtered = all.where((p) => p.isBestBadge).toList();
      filtered.sort((a, b) =>
          (b.likesCount + b.salesCount).compareTo(a.likesCount + a.salesCount));
      return filtered;
    }
    return all.where((p) => p.isNewBadge).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likedIds = ref.watch(likedProductIdsProvider);
    final repo = ref.watch(homeRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: FutureBuilder<List<ProductModel>>(
        future: _fetch(repo),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const ProductGridShimmer();
          }
          if (snapshot.hasError) {
            return const ErrorStateView(message: '작품 목록을 불러오지 못했습니다.');
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.inventory_2_outlined,
              title: '표시할 작품이 없습니다.',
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
              final p = items[idx];
              return ProductCard(
                product: p,
                isLiked: likedIds.contains(p.id) || p.likes,
                onTap: () => context.push('/product/${p.id}'),
                onToggleLike: () => toggleProductLikeWithAuth(context, ref, p.id),
              );
            },
          );
        },
      ),
    );
  }
}
