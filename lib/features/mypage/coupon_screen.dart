import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/state_views.dart';
import '../../models/coupon_model.dart';
import '../../repositories/cart_order_repository.dart';
import '../auth/auth_provider.dart';

final _couponsProvider = FutureProvider<List<CouponModel>>((ref) async {
  return ref.watch(cartOrderRepositoryProvider).getCoupons();
});

class CouponScreen extends ConsumerStatefulWidget {
  const CouponScreen({super.key});

  @override
  ConsumerState<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends ConsumerState<CouponScreen> {
  final _codeCtrl = TextEditingController();
  bool _registering = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() => _registering = true);
    try {
      await ref.read(cartOrderRepositoryProvider).registerCoupon(code);
      _codeCtrl.clear();
      ref.invalidate(_couponsProvider);
      await ref.read(authProvider.notifier).refreshProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('쿠폰이 등록되었습니다!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(extractApiError(e, '쿠폰 등록에 실패했습니다.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final couponsAsync = ref.watch(_couponsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('내 쿠폰함')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeCtrl,
                    decoration: const InputDecoration(
                      hintText: '쿠폰 번호를 입력하세요',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: _registering ? null : _register,
                    child: const Text('등록'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: couponsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ErrorStateView(
                message: '쿠폰 목록을 불러오지 못했습니다.',
                onRetry: () => ref.invalidate(_couponsProvider),
              ),
              data: (coupons) {
                if (coupons.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.confirmation_number_outlined,
                    title: '보유 중인 쿠폰이 없습니다.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: coupons.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final c = coupons[idx];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${formatPrice(c.discountPrice)} 할인',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: c.isUsable
                                        ? AppColors.primaryContainer
                                        : AppColors.badgeNewBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    c.isUsable ? '사용 가능' : c.status,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: c.isUsable
                                          ? AppColors.primaryDark
                                          : AppColors.badgeNewFg,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            if (c.content.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                c.content,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              '${formatPrice(c.minimumUsageAmount)} 이상 구매 시 · ${formatDate(c.startDate)} ~ ${formatDate(c.endDate)}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
