import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/state_views.dart';
import '../../models/order_model.dart';
import '../../repositories/cart_order_repository.dart';

final _ordersProvider = FutureProvider<List<OrderModel>>((ref) async {
  return ref.watch(cartOrderRepositoryProvider).getOrders();
});

class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(_ordersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('주문내역')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorStateView(
          message: '주문내역을 불러오지 못했습니다.',
          onRetry: () => ref.invalidate(_ordersProvider),
        ),
        data: (orders) {
          if (orders.isEmpty) {
            return EmptyStateView(
              icon: Icons.receipt_long_outlined,
              title: '주문 내역이 없습니다.',
              actionLabel: '쇼핑하러 가기',
              onAction: () => context.go('/'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_ordersProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, idx) {
                final order = orders[idx];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              formatDate(order.orderDate),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: order.isCancelled
                                    ? AppColors.badgeNewBg
                                    : AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                order.isCancelled ? '주문취소' : '주문완료',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: order.isCancelled
                                      ? AppColors.badgeNewFg
                                      : AppColors.primaryDark,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              order.orderCode,
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        for (final item in order.orderItems)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => context
                                      .push('/product/${item.productId}'),
                                  child: LuckyImage(
                                    fileName: item.image,
                                    width: 54,
                                    height: 54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.productName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        '${item.count}개 · ${formatPrice(item.discountPrice > 0 ? item.discountPrice : item.orderPrice)}',
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!order.isCancelled)
                                  TextButton(
                                    onPressed: () => context.push(
                                      '/review/add',
                                      extra: {
                                        'productId': item.productId,
                                        'productName': item.productName,
                                      },
                                    ),
                                    child: const Text('리뷰작성',
                                        style: TextStyle(fontSize: 12)),
                                  ),
                              ],
                            ),
                          ),
                        const Divider(height: 18),
                        Row(
                          children: [
                            Text(
                              '결제금액 ${formatPrice(order.totalPrice)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const Spacer(),
                            if (!order.isCancelled)
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 36),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                ),
                                onPressed: () =>
                                    _confirmCancel(context, ref, order.orderId),
                                child: const Text('주문 취소',
                                    style: TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                      ],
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

  Future<void> _confirmCancel(
      BuildContext context, WidgetRef ref, int orderId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('주문을 취소할까요?'),
        content: const Text('취소 후에는 되돌릴 수 없습니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('닫기'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('주문 취소'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(cartOrderRepositoryProvider).cancelOrder(orderId);
      ref.invalidate(_ordersProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('주문이 취소되었습니다.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '주문 취소에 실패했습니다.'))),
        );
      }
    }
  }
}
