import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/lucky_image.dart';
import '../../models/cart_item_model.dart';
import '../../models/coupon_model.dart';
import '../../repositories/cart_order_repository.dart';
import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart';

class OrderCheckoutScreen extends ConsumerStatefulWidget {
  const OrderCheckoutScreen({super.key, required this.items});

  final List<CartItemModel> items;

  @override
  ConsumerState<OrderCheckoutScreen> createState() =>
      _OrderCheckoutScreenState();
}

class _OrderCheckoutScreenState extends ConsumerState<OrderCheckoutScreen> {
  List<CouponModel> _coupons = [];
  CouponModel? _selectedCoupon;
  bool _loadingCoupons = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  Future<void> _loadCoupons() async {
    try {
      final list = await ref.read(cartOrderRepositoryProvider).getCoupons();
      if (mounted) {
        setState(() {
          _coupons = list;
          _loadingCoupons = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingCoupons = false);
    }
  }

  int get _subtotal =>
      widget.items.fold<int>(0, (sum, e) => sum + e.lineFinalTotal);

  int get _couponDiscount {
    final c = _selectedCoupon;
    if (c == null) return 0;
    return min(c.discountPrice, _subtotal);
  }

  int get _finalAmount => max(0, _subtotal - _couponDiscount);

  Future<void> _placeOrder() async {
    setState(() => _submitting = true);
    try {
      final repo = ref.read(cartOrderRepositoryProvider);
      await repo.createOrder(
        couponId: _selectedCoupon?.id,
        cartItems: widget.items
            .map((e) => {'productId': e.productId, 'qty': e.qty})
            .toList(),
      );
      await ref.read(cartProvider.notifier).load();
      await ref.read(authProvider.notifier).refreshProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('주문이 완료되었습니다!')),
      );
      context.go('/orders');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '주문 처리에 실패했습니다.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authProvider).profile;

    return Scaffold(
      appBar: AppBar(title: const Text('주문서')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (profile != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('주문자 정보',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text('${profile.nickName} (${profile.email})'),
                          if (profile.phone != null &&
                              profile.phone!.isNotEmpty)
                            Text(profile.phone!,
                                style: const TextStyle(
                                    color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('주문 상품 (${widget.items.length})',
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        for (final item in widget.items)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                LuckyImage(
                                  fileName: item.imageName,
                                  width: 56,
                                  height: 56,
                                  borderRadius: BorderRadius.circular(8),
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
                                        '수량 ${item.qty}개 · ${formatPrice(item.lineFinalTotal)}',
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('쿠폰 적용',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        if (_loadingCoupons)
                          const LinearProgressIndicator()
                        else if (_coupons.isEmpty)
                          const Text('보유 중인 쿠폰이 없습니다.',
                              style: TextStyle(color: AppColors.textMuted))
                        else
                          DropdownButtonFormField<CouponModel?>(
                            initialValue: _selectedCoupon,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              hintText: '적용할 쿠폰을 선택하세요',
                            ),
                            items: [
                              const DropdownMenuItem<CouponModel?>(
                                value: null,
                                child: Text('쿠폰 사용 안 함'),
                              ),
                              ..._coupons.map((c) {
                                final eligible = c.isUsable &&
                                    _subtotal >= c.minimumUsageAmount;
                                return DropdownMenuItem<CouponModel?>(
                                  value: c,
                                  enabled: eligible,
                                  child: Text(
                                    '${c.name} (-${formatPrice(c.discountPrice)})${eligible ? '' : ' [조건미달]'}',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          eligible ? null : AppColors.textMuted,
                                    ),
                                  ),
                                );
                              }),
                            ],
                            onChanged: (v) =>
                                setState(() => _selectedCoupon = v),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.badgeEventBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: AppColors.badgeEventFg, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '테스트 주문 처리입니다. Toss PG 실결제 연동은 Phase 4에서 추가됩니다.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.badgeEventFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border:
                    const Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('주문 금액'),
                      Text(formatPrice(_subtotal)),
                    ],
                  ),
                  if (_couponDiscount > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('쿠폰 할인',
                            style: TextStyle(color: AppColors.primaryDark)),
                        Text('-${formatPrice(_couponDiscount)}',
                            style: const TextStyle(color: AppColors.primaryDark)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('최종 결제 금액',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      Text(
                        formatPrice(_finalAmount),
                        style: const TextStyle(
                          fontSize: 20,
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
                      onPressed: _submitting ? null : _placeOrder,
                      child: Text(_submitting
                          ? '주문 처리 중...'
                          : '${formatPrice(_finalAmount)} 주문 완료하기'),
                    ),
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
