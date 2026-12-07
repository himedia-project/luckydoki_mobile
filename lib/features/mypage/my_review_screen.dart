import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/state_views.dart';
import '../../models/review_model.dart';
import '../../repositories/product_repository.dart';

final _myReviewsProvider = FutureProvider<List<ReviewModel>>((ref) async {
  return ref.watch(productRepositoryProvider).getMyReviews();
});

class MyReviewScreen extends ConsumerWidget {
  const MyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(_myReviewsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('내 리뷰')),
      body: reviewsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorStateView(
          message: '리뷰 목록을 불러오지 못했습니다.',
          onRetry: () => ref.invalidate(_myReviewsProvider),
        ),
        data: (reviews) {
          if (reviews.isEmpty) {
            return const EmptyStateView(
              icon: Icons.rate_review_outlined,
              title: '작성한 리뷰가 없습니다.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_myReviewsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final r = reviews[idx];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => context.push('/product/${r.productId}'),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.productName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                formatDate(r.createdAt),
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                i < r.rating.round()
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 16,
                                color: AppColors.star,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(r.content),
                          if (r.imageName != null &&
                              r.imageName!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            LuckyImage(
                              fileName: r.imageName,
                              width: 96,
                              height: 96,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
