import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/like_helper.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/state_views.dart';
import '../../models/community_model.dart';
import '../../models/product_model.dart';
import '../../repositories/search_repository.dart';
import '../mypage/likes_provider.dart';

const _recentSearchKey = 'recent_search_keywords';

final _popularKeywordsProvider = FutureProvider<List<String>>((ref) async {
  try {
    return await ref.watch(searchRepositoryProvider).getPopularKeywords(limit: 8);
  } catch (_) {
    return const [];
  }
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialKeyword});

  final String? initialKeyword;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  late final TabController _tabController;

  List<String> _recentKeywords = [];
  List<ProductModel> _productResults = [];
  List<CommunityModel> _communityResults = [];
  bool _hasSearched = false;
  bool _isSearching = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadHistory();
    if (widget.initialKeyword != null &&
        widget.initialKeyword!.trim().isNotEmpty) {
      _controller.text = widget.initialKeyword!.trim();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _performSearch(widget.initialKeyword!.trim());
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_recentSearchKey) ?? [];
    if (mounted) setState(() => _recentKeywords = saved);
  }

  Future<void> _saveKeyword(String keyword) async {
    final list = List<String>.from(_recentKeywords);
    list.remove(keyword);
    list.insert(0, keyword);
    if (list.length > 12) list.removeRange(12, list.length);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentSearchKey, list);
    if (mounted) setState(() => _recentKeywords = list);
  }

  Future<void> _removeKeyword(String keyword) async {
    final list = List<String>.from(_recentKeywords)..remove(keyword);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentSearchKey, list);
    if (mounted) setState(() => _recentKeywords = list);
  }

  Future<void> _clearAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentSearchKey);
    if (mounted) setState(() => _recentKeywords = []);
  }

  Future<void> _performSearch(String raw) async {
    final query = raw.trim();
    if (query.isEmpty) {
      setState(() {
        _hasSearched = false;
        _productResults = [];
        _communityResults = [];
      });
      return;
    }

    FocusScope.of(context).unfocus();
    _controller.text = query;
    _saveKeyword(query);

    setState(() {
      _hasSearched = true;
      _isSearching = true;
      _error = null;
    });

    try {
      final repo = ref.read(searchRepositoryProvider);
      final results = await Future.wait([
        repo.searchProducts(query),
        repo.searchCommunities(query).catchError((_) => <CommunityModel>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _productResults = results[0] as List<ProductModel>;
        _communityResults = results[1] as List<CommunityModel>;
        _isSearching = false;
      });
      ref.invalidate(_popularKeywordsProvider);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _error = '검색 중 오류가 발생했습니다.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final popularAsync = ref.watch(_popularKeywordsProvider);
    final likedIds = ref.watch(likedProductIdsProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          onSubmitted: _performSearch,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: '작품, 태그, 커뮤니티를 검색하세요',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _controller.clear();
                      _performSearch('');
                    },
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
        ),
      ),
      body: !_hasSearched
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_recentKeywords.isNotEmpty) ...[
                  Row(
                    children: [
                      Text(
                        '최근 검색어',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _clearAllHistory,
                        child: const Text('전체 삭제',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _recentKeywords
                        .map(
                          (kw) => InputChip(
                            label: Text(kw),
                            onPressed: () => _performSearch(kw),
                            onDeleted: () => _removeKeyword(kw),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                ],
                Text(
                  '인기 검색어',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                popularAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (keywords) {
                    if (keywords.isEmpty) {
                      return const Text(
                        '추천 키워드: 은반지, 키링, 반려동물, 스티커',
                        style: TextStyle(color: AppColors.textMuted),
                      );
                    }
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (int i = 0; i < keywords.length; i++)
                          ActionChip(
                            avatar: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            label: Text(keywords[i]),
                            onPressed: () => _performSearch(keywords[i]),
                          ),
                      ],
                    );
                  },
                ),
              ],
            )
          : Column(
              children: [
                TabBar(
                  controller: _tabController,
                  tabs: [
                    Tab(text: '작품 (${_productResults.length})'),
                    Tab(text: '커뮤니티 (${_communityResults.length})'),
                  ],
                ),
                Expanded(
                  child: _isSearching
                      ? const ProductGridShimmer()
                      : _error != null
                          ? ErrorStateView(
                              message: _error!,
                              onRetry: () => _performSearch(_controller.text),
                            )
                          : TabBarView(
                              controller: _tabController,
                              children: [
                                _productResults.isEmpty
                                    ? const EmptyStateView(
                                        icon: Icons.search_off_rounded,
                                        title: '검색된 작품이 없습니다.',
                                        subtitle: '다른 키워드로 다시 검색해보세요.',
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
                                        itemCount: _productResults.length,
                                        itemBuilder: (context, idx) {
                                          final p = _productResults[idx];
                                          final isLiked =
                                              likedIds.contains(p.id) ||
                                                  p.likes;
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
                                _communityResults.isEmpty
                                    ? const EmptyStateView(
                                        icon: Icons.forum_outlined,
                                        title: '검색된 게시글이 없습니다.',
                                      )
                                    : ListView.separated(
                                        padding: const EdgeInsets.all(16),
                                        itemCount: _communityResults.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(height: 12),
                                        itemBuilder: (context, idx) {
                                          final post = _communityResults[idx];
                                          return Card(
                                            child: ListTile(
                                              contentPadding:
                                                  const EdgeInsets.all(12),
                                              onTap: () => context.push(
                                                  '/community/${post.id}'),
                                              leading: post
                                                      .uploadFileNames.isNotEmpty
                                                  ? LuckyImage(
                                                      fileName: post
                                                          .uploadFileNames.first,
                                                      width: 56,
                                                      height: 56,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    )
                                                  : const CircleAvatar(
                                                      child: Icon(
                                                          Icons.article_outlined),
                                                    ),
                                              title: Text(
                                                post.title.isNotEmpty
                                                    ? post.title
                                                    : post.nickName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w700),
                                              ),
                                              subtitle: Text(
                                                '${post.nickName} · ${formatDate(post.createdAt)}\n${post.content}',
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
