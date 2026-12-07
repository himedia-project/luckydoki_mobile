import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/like_helper.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/state_views.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../repositories/category_repository.dart';
import '../mypage/likes_provider.dart';

enum CategorySortOption {
  recommended('추천순'),
  popular('인기순'),
  lowPrice('낮은가격순'),
  discount('할인율순');

  const CategorySortOption(this.label);
  final String label;
}

class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key, this.initialSubCategoryId});

  final int? initialSubCategoryId;

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  List<CategoryModel> _mains = [];
  List<CategoryModel> _subs = [];
  List<CategoryModel> _children = [];
  List<ProductModel> _products = [];

  int? _selectedMainId;
  int? _selectedSubId;
  int? _selectedChildId;

  bool _loadingMeta = true;
  bool _loadingProducts = false;
  String? _error;
  CategorySortOption _sort = CategorySortOption.recommended;

  @override
  void initState() {
    super.initState();
    _initLoad();
  }

  Future<void> _initLoad() async {
    setState(() {
      _loadingMeta = true;
      _error = null;
    });
    try {
      final repo = ref.read(categoryRepositoryProvider);
      final mains = await repo.getMainCategories();
      if (!mounted) return;
      _mains = mains;
      if (mains.isNotEmpty) {
        final firstMain = mains.first.categoryId;
        await _selectMain(firstMain, initialSubId: widget.initialSubCategoryId);
      }
      if (mounted) setState(() => _loadingMeta = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingMeta = false;
          _error = '카테고리를 불러오지 못했습니다.';
        });
      }
    }
  }

  Future<void> _selectMain(int mainId, {int? initialSubId}) async {
    setState(() {
      _selectedMainId = mainId;
      _selectedSubId = null;
      _selectedChildId = null;
      _children = [];
      _loadingProducts = true;
    });
    try {
      final repo = ref.read(categoryRepositoryProvider);
      final subs = await repo.getSubCategories(mainId);
      if (!mounted) return;
      _subs = subs;
      if (initialSubId != null && subs.any((s) => s.categoryId == initialSubId)) {
        await _selectSub(initialSubId);
      } else if (subs.isNotEmpty) {
        await _selectSub(subs.first.categoryId);
      } else {
        final products = await repo.getProductsByCategory(mainId);
        if (mounted) {
          setState(() {
            _products = products;
            _loadingProducts = false;
          });
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loadingProducts = false);
    }
  }

  Future<void> _selectSub(int subId) async {
    setState(() {
      _selectedSubId = subId;
      _selectedChildId = null;
      _loadingProducts = true;
    });
    try {
      final repo = ref.read(categoryRepositoryProvider);
      final results = await Future.wait([
        repo.getChildCategories(subId),
        repo.getProductsByCategory(subId),
      ]);
      if (!mounted) return;
      setState(() {
        _children = results[0] as List<CategoryModel>;
        _products = results[1] as List<ProductModel>;
        _loadingProducts = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingProducts = false);
    }
  }

  Future<void> _selectChild(int? childId) async {
    final targetId = childId ?? _selectedSubId ?? _selectedMainId;
    if (targetId == null) return;
    setState(() {
      _selectedChildId = childId;
      _loadingProducts = true;
    });
    try {
      final products = await ref
          .read(categoryRepositoryProvider)
          .getProductsByCategory(targetId);
      if (mounted) {
        setState(() {
          _products = products;
          _loadingProducts = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingProducts = false);
    }
  }

  List<ProductModel> get _sortedProducts {
    final list = List<ProductModel>.from(_products);
    switch (_sort) {
      case CategorySortOption.recommended:
        return list;
      case CategorySortOption.popular:
        list.sort((a, b) =>
            (b.likesCount + b.salesCount).compareTo(a.likesCount + a.salesCount));
        return list;
      case CategorySortOption.lowPrice:
        list.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
        return list;
      case CategorySortOption.discount:
        list.sort((a, b) => b.discountRate.compareTo(a.discountRate));
        return list;
    }
  }

  @override
  Widget build(BuildContext context) {
    final likedIds = ref.watch(likedProductIdsProvider);
    final sorted = _sortedProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '카테고리',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.go('/search'),
          ),
        ],
      ),
      body: _loadingMeta
          ? const ProductGridShimmer()
          : _error != null
              ? ErrorStateView(message: _error!, onRetry: _initLoad)
              : Column(
                  children: [
                    // Main category tabs
                    SizedBox(
                      height: 46,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        itemCount: _mains.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final m = _mains[idx];
                          final selected = m.categoryId == _selectedMainId;
                          return ChoiceChip(
                            label: Text(m.name),
                            selected: selected,
                            onSelected: (_) => _selectMain(m.categoryId),
                          );
                        },
                      ),
                    ),

                    // Sub-category circles
                    if (_subs.isNotEmpty)
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                          itemCount: _subs.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, idx) {
                            final sub = _subs[idx];
                            final selected = sub.categoryId == _selectedSubId;
                            return GestureDetector(
                              onTap: () => _selectSub(sub.categoryId),
                              child: SizedBox(
                                width: 66,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: selected
                                              ? AppColors.primary
                                              : AppColors.divider,
                                          width: selected ? 2 : 1,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: LuckyImage(
                                        fileName: sub.logo,
                                        fallbackIcon: Icons.category_outlined,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      sub.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: selected
                                            ? AppColors.primaryDark
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                    // Child category filter chips
                    if (_children.isNotEmpty)
                      SizedBox(
                        height: 42,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: FilterChip(
                                label: const Text('전체'),
                                selected: _selectedChildId == null,
                                onSelected: (_) => _selectChild(null),
                              ),
                            ),
                            for (final child in _children)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: FilterChip(
                                  label: Text(child.name),
                                  selected:
                                      _selectedChildId == child.categoryId,
                                  onSelected: (_) =>
                                      _selectChild(child.categoryId),
                                ),
                              ),
                          ],
                        ),
                      ),

                    // Sort bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                      child: Row(
                        children: [
                          Text(
                            '총 ${sorted.length}개',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const Spacer(),
                          DropdownButton<CategorySortOption>(
                            value: _sort,
                            underline: const SizedBox.shrink(),
                            isDense: true,
                            items: CategorySortOption.values
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e.label,
                                        style: const TextStyle(fontSize: 13)),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _sort = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(),

                    // Product Grid
                    Expanded(
                      child: _loadingProducts
                          ? const ProductGridShimmer()
                          : sorted.isEmpty
                              ? const EmptyStateView(
                                  icon: Icons.inventory_2_outlined,
                                  title: '해당 카테고리에 작품이 없습니다.',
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
                                  itemCount: sorted.length,
                                  itemBuilder: (context, idx) {
                                    final p = sorted[idx];
                                    final isLiked =
                                        likedIds.contains(p.id) || p.likes;
                                    return ProductCard(
                                      product: p,
                                      isLiked: isLiked,
                                      onTap: () =>
                                          context.push('/product/${p.id}'),
                                      onToggleLike: () =>
                                          toggleProductLikeWithAuth(
                                              context, ref, p.id),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
    );
  }
}
