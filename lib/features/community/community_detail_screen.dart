import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/state_views.dart';
import '../../models/comment_model.dart';
import '../../models/community_model.dart';
import '../../repositories/community_repository.dart';
import '../auth/auth_provider.dart';

class CommunityDetailScreen extends ConsumerStatefulWidget {
  const CommunityDetailScreen({super.key, required this.communityId});

  final int communityId;

  @override
  ConsumerState<CommunityDetailScreen> createState() =>
      _CommunityDetailScreenState();
}

class _CommunityDetailScreenState extends ConsumerState<CommunityDetailScreen> {
  final _imageCtrl = PageController();
  final _commentCtrl = TextEditingController();

  CommunityModel? _post;
  List<CommentModel> _comments = [];
  bool _loading = true;
  bool _postingComment = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _imageCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(communityRepositoryProvider);
      final results = await Future.wait([
        repo.getCommunityDetail(widget.communityId),
        repo.getComments(widget.communityId),
      ]);
      if (!mounted) return;
      setState(() {
        _post = results[0] as CommunityModel;
        _comments = results[1] as List<CommentModel>;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '게시글을 불러오지 못했습니다.';
        });
      }
    }
  }

  Future<void> _submitComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    if (!ref.read(authProvider).isAuthenticated) {
      context.push('/login');
      return;
    }
    setState(() => _postingComment = true);
    try {
      await ref
          .read(communityRepositoryProvider)
          .postComment(widget.communityId, text);
      _commentCtrl.clear();
      if (mounted) FocusScope.of(context).unfocus();
      final freshComments = await ref
          .read(communityRepositoryProvider)
          .getComments(widget.communityId);
      if (mounted) {
        setState(() {
          _comments = freshComments;
          _postingComment = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _postingComment = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '댓글 등록에 실패했습니다.'))),
        );
      }
    }
  }

  Future<void> _deleteComment(int commentId) async {
    try {
      await ref
          .read(communityRepositoryProvider)
          .deleteComment(widget.communityId, commentId);
      setState(() => _comments.removeWhere((c) => c.id == commentId));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '댓글 삭제에 실패했습니다.'))),
        );
      }
    }
  }

  Future<void> _deletePost() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('게시글 삭제'),
        content: const Text('정말 이 게시글을 삭제할까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref
          .read(communityRepositoryProvider)
          .deleteCommunity(widget.communityId);
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '게시글 삭제에 실패했습니다.'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authProvider).profile;
    final isOwner =
        profile != null && _post != null && profile.nickName == _post!.nickName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('커뮤니티 상세'),
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _deletePost,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _post == null
              ? ErrorStateView(
                  message: _error ?? '게시글을 찾을 수 없습니다.',
                  onRetry: _load,
                )
              : Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _load,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            InkWell(
                              onTap: _post!.shopId != null
                                  ? () => context.push('/shop/${_post!.shopId}')
                                  : null,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: AppColors.primaryContainer,
                                    child: ClipOval(
                                      child: LuckyImage(
                                        fileName: _post!.authorImage,
                                        width: 40,
                                        height: 40,
                                        fallbackIcon: Icons.person_outline,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _post!.nickName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800),
                                      ),
                                      Text(
                                        formatDate(_post!.createdAt),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (_post!.uploadFileNames.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                height: 260,
                                child: PageView.builder(
                                  controller: _imageCtrl,
                                  itemCount: _post!.uploadFileNames.length,
                                  itemBuilder: (_, idx) => LuckyImage(
                                    fileName: _post!.uploadFileNames[idx],
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              if (_post!.uploadFileNames.length > 1)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Center(
                                    child: SmoothPageIndicator(
                                      controller: _imageCtrl,
                                      count: _post!.uploadFileNames.length,
                                      effect: const WormEffect(
                                        dotHeight: 6,
                                        dotWidth: 6,
                                        activeDotColor: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                            const SizedBox(height: 16),
                            if (_post!.title.isNotEmpty) ...[
                              Text(
                                _post!.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Text(
                              _post!.content,
                              style: const TextStyle(height: 1.6, fontSize: 15),
                            ),
                            if (_post!.tagList.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: _post!.tagList
                                    .map((t) => Chip(label: Text('#${t.name}')))
                                    .toList(),
                              ),
                            ],
                            if (_post!.productDTOs.isNotEmpty) ...[
                              const SizedBox(height: 18),
                              const Text(
                                '태그된 작품',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                              const SizedBox(height: 8),
                              for (final p in _post!.productDTOs)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Card(
                                    child: ListTile(
                                      onTap: () =>
                                          context.push('/product/${p.id}'),
                                      leading: LuckyImage(
                                        fileName: p.thumbnail,
                                        width: 50,
                                        height: 50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      title: Text(
                                        p.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                                      subtitle: Text(
                                        formatPrice(p.effectivePrice),
                                        style: const TextStyle(
                                            color: AppColors.primaryDark,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      trailing: const Icon(
                                          Icons.chevron_right_rounded),
                                    ),
                                  ),
                                ),
                            ],
                            const SizedBox(height: 20),
                            const Divider(),
                            const SizedBox(height: 14),
                            Text(
                              '댓글 (${_comments.length})',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                            const SizedBox(height: 10),
                            if (_comments.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Text(
                                  '첫 번째 댓글을 남겨보세요!',
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                              )
                            else
                              for (final c in _comments)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        child: ClipOval(
                                          child: LuckyImage(
                                            fileName: c.profileImage,
                                            width: 32,
                                            height: 32,
                                            fallbackIcon: Icons.person_outline,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  c.nickName,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 13),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  formatDate(c.createdAt),
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      color:
                                                          AppColors.textMuted),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(c.content),
                                          ],
                                        ),
                                      ),
                                      if (profile != null &&
                                          profile.nickName == c.nickName)
                                        IconButton(
                                          icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18),
                                          onPressed: () => _deleteComment(c.id),
                                        ),
                                    ],
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          border: const Border(
                              top: BorderSide(color: AppColors.divider)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _commentCtrl,
                                decoration: const InputDecoration(
                                  hintText: '댓글을 입력하세요...',
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _postingComment ? null : _submitComment,
                              icon: const Icon(Icons.send_rounded, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
