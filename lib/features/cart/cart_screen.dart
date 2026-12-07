import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/state_views.dart';
import '../auth/auth_provider.dart';
import 'cart_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final Set<int> _selectedIds = {};
  bool _initializedSelection = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(authProvider).isAuthenticated) {
        ref.read(cartProvider.notifier).load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = ref.watch(authProvider).isAuthenticated;
    final cartAsync = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('장바구니')),
      body: !isAuth
          ? EmptyStateView(
              icon: Icons.shopping_bag_outlined,
              title: '로그인이 필요합니다',
              subtitle: '장바구니를 확인하려면 로그인해주세요.',
              actionLabel: '로그인하기',
              onAction: () => context.push('/login'),
            )
          : cartAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ErrorStateView(
                message: '장바구니를 불러오지 못했습니다.',
                onRetry: () => ref.read(cartProvider.notifier).load(),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.shopping_cart_outlined,
                    title: '장바구니가 비어있어요',
                    subtitle: '마음에 드는 핸드메이드 작품을 담아보세요!',
                    actionLabel: '작품 둘러보기',
                    onAction: () => context.go('/'),
                  );
                }

                if (!_initializedSelection) {
                  _selectedIds.addAll(items.map((e) => e.cartItemId));
                  _initializedSelection = true;
                }

                final validIds = items.map((e) => e.cartItemId).toSet();
                _selectedIds.removeWhere((id) => !validIds.contains(id));

                final selectedItems = items
                    .where((e) => _selectedIds.contains(e.cartItemId))
                    .toList();
                final allSelected =
                    selectedItems.length == items.length && items.isNotEmpty;

                final totalOriginal = selectedItems.fold<int>(
                    0, (sum, e) => sum + e.lineOriginalTotal);
                final totalFinal = selectedItems.fold<int>(
                    0, (sum, e) => sum + e.lineFinalTotal);
                final discount = totalOriginal - totalFinal;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: Row(
                        children: [
                          Checkbox(
                            value: allSelected,
                            activeColor: AppColors.primary,
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _selectedIds.addAll(validIds);
                                } else {
                                  _selectedIds.clear();
                                }
                              });
                            },
                          ),
                          Text('전체 선택 (${selectedItems.length}/${items.length})'),
                          const Spacer(),
                          TextButton(
                            onPressed: selectedItems.isEmpty
                                ? null
                                : () async {
                                    await ref
                                        .read(cartProvider.notifier)
                                        .removeSelected(_selectedIds.toList());
                                  },
                            child: const Text('선택 삭제'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => ref.read(cartProvider.notifier).load(),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, idx) {
                            final item = items[idx];
                            final checked =
                                _selectedIds.contains(item.cartItemId);
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Checkbox(
                                      value: checked,
                                      activeColor: AppColors.primary,
                                      onChanged: (v) {
                                        setState(() {
                                          if (v == true) {
                                            _selectedIds.add(item.cartItemId);
                                          } else {
                                            _selectedIds
                                                .remove(item.cartItemId);
                                          }
                                        });
                                      },
                                    ),
                                    GestureDetector(
                                      onTap: () => context
                                          .push('/product/${item.productId}'),
                                      child: LuckyImage(
                                        fileName: item.imageName,
                                        width: 78,
                                        height: 78,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.productName,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700),
                                                ),
                                              ),
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: const Icon(
                                                    Icons.close_rounded,
                                                    size: 18),
                                                onPressed: () => ref
                                                    .read(cartProvider.notifier)
                                                    .removeItem(
                                                        item.cartItemId),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            formatPrice(item.lineFinalTotal),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              _QtyButton(
                                                icon: Icons.remove_rounded,
                                                onTap: item.qty > 1
                                                    ? () => ref
                                                        .read(cartProvider
                                                            .notifier)
                                                        .updateQty(
                                                            item.cartItemId,
                                                            item.qty - 1)
                                                    : null,
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12),
                                                child: Text(
                                                  '${item.qty}',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700),
                                                ),
                                              ),
                                              _QtyButton(
                                                icon: Icons.add_rounded,
                                                onTap: () => ref
                                                    .read(cartProvider.notifier)
                                                    .updateQty(item.cartItemId,
                                                        item.qty + 1),
                                              ),
                                            ],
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
                    ),
                    SafeArea(
                      top: false,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          border: const Border(
                              top: BorderSide(color: AppColors.divider)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('상품 금액',
                                    style: TextStyle(
                                        color: AppColors.textSecondary)),
                                Text(formatPrice(totalOriginal)),
                              ],
                            ),
                            if (discount > 0) ...[
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('상품 할인',
                                      style: TextStyle(
                                          color: AppColors.badgeBestFg)),
                                  Text(
                                    '-${formatPrice(discount)}',
                                    style: const TextStyle(
                                        color: AppColors.badgeBestFg),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('결제 예정 금액',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w800)),
                                Text(
                                  formatPrice(totalFinal),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: selectedItems.isEmpty
                                    ? null
                                    : () => context.push('/checkout',
                                        extra: selectedItems),
                                child: Text(
                                    '총 ${selectedItems.length}건 주문하기'),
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
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFDDDDDD)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? AppColors.textMuted : null,
        ),
      ),
    );
  }
}
