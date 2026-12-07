import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/state_views.dart';
import '../../models/community_model.dart';
import '../../repositories/community_repository.dart';
import '../auth/auth_provider.dart';

class CommunityListScreen extends ConsumerStatefulWidget {
  const CommunityListScreen({super.key});

  @override
  ConsumerState<CommunityListScreen> createState() =>
      _CommunityListScreenState();
}

class _CommunityListScreenState extends ConsumerState<CommunityListScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();

  final List<CommunityModel> _items = [];
  int _page = 1;
  bool _hasNext = true;
  bool _loading = true;
  bool _loadingMore = false;
  bool _showSearch = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFirstPage();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 240 &&
        !_loadingMore &&
        _hasNext &&
        !_loading) {
      _loadNextPage();
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
      _hasNext = true;
    });
    try {
      final res = await ref.read(communityRepositoryProvider).getCommunities(
            page: 1,
            size: 10,
            searchKeyword: _searchCtrl.text,
          );
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(res.dtoList);
        _page = res.current;
        _hasNext = res.dtoList.length >= 10 && res.current < res.totalPage;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '커뮤니티 게시글을 불러오지 못했습니다.';
        });
      }
    }
  }

  Future<void> _loadNextPage() async {
    setState(() => _loadingMore = true);
    try {
      final nextPage = _page + 1;
      final res = await ref.read(communityRepositoryProvider).getCommunities(
            page: nextPage,
            size: 10,
            searchKeyword: _searchCtrl.text,
          );
      if (!mounted) return;
      setState(() {
        _items.addAll(res.dtoList);
        _page = nextPage;
        _hasNext = res.dtoList.length >= 10 && nextPage < res.totalPage;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = ref.watch(authProvider).isAuthenticated;

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _loadFirstPage(),
                decoration: const InputDecoration(
                  hintText: '커뮤니티 검색',
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              )
            : const Text(
                '커뮤니티',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () {
              setState(() {
                if (_showSearch) {
                  _searchCtrl.clear();
                  _showSearch = false;
                  _loadFirstPage();
                } else {
                  _showSearch = true;
                }
              });
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () async {
          if (!isAuth) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('글쓰기는 로그인 후 이용할 수 있습니다.'),
                action: SnackBarAction(
                  label: '로그인',
                  onPressed: () => context.push('/login'),
                ),
              ),
            );
            return;
          }
          final created = await context.push<bool>('/community/new');
          if (created == true) {
            _loadFirstPage();
          }
        },
        icon: const Icon(Icons.edit_rounded),
        label: const Text('글쓰기', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const CommunityListShimmer()
          : _error != null
              ? ErrorStateView(message: _error!, onRetry: _loadFirstPage)
              : _items.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.forum_outlined,
                      title: '등록된 게시글이 없습니다.',
                    )
                  : RefreshIndicator(
                      onRefresh: _loadFirstPage,
                      child: ListView.separated(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                        itemCount: _items.length + (_loadingMore ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, idx) {
                          if (idx >= _items.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          final post = _items[idx];
                          return _CommunityFeedCard(
                            post: post,
                            onTap: () async {
                              final deleted = await context
                                  .push<bool>('/community/${post.id}');
                              if (deleted == true) {
                                _loadFirstPage();
                              }
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}

class _CommunityFeedCard extends StatelessWidget {
  const _CommunityFeedCard({required this.post, required this.onTap});

  final CommunityModel post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primaryContainer,
                    child: ClipOval(
                      child: LuckyImage(
                        fileName: post.authorImage,
                        width: 36,
                        height: 36,
                        fallbackIcon: Icons.person_outline,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.nickName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          formatDate(post.createdAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (post.uploadFileNames.isNotEmpty) ...[
                const SizedBox(height: 12),
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 10,
                      child: LuckyImage(
                        fileName: post.uploadFileNames.first,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    if (post.uploadFileNames.length > 1)
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${post.uploadFileNames.length - 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              if (post.title.isNotEmpty)
                Text(
                  post.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                post.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              if (post.tagList.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: post.tagList
                      .take(4)
                      .map(
                        (t) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '#${t.name}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              if (post.productDTOs.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      LuckyImage(
                        fileName: post.productDTOs.first.thumbnail,
                        width: 40,
                        height: 40,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.productDTOs.first.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              formatPrice(
                                  post.productDTOs.first.effectivePrice),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
