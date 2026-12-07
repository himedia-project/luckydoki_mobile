import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/lucky_image.dart';
import '../auth/auth_provider.dart';

class MyPageScreen extends ConsumerWidget {
  const MyPageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final profile = auth.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '마이페이지',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => context.push('/cart'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(authProvider.notifier).refreshProfile(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: auth.isAuthenticated && profile != null
                    ? Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AppColors.primaryContainer,
                            child: ClipOval(
                              child: LuckyImage(
                                fileName: profile.profileImage,
                                width: 60,
                                height: 60,
                                fallbackIcon: Icons.person_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      profile.nickName,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        profile.roleName,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  profile.email,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: '프로필 수정',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => context.push('/profile/edit'),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '로그인하고 럭키도키의 혜택을 누리세요',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '주문내역, 찜한 작품, 쿠폰 및 커뮤니티 글쓰기를 이용할 수 있어요.',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () => context.push('/login'),
                              child: const Text('로그인 / 회원가입'),
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 14),

            // 4 Quick Tiles
            if (auth.isAuthenticated)
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      _QuickStatTile(
                        icon: Icons.receipt_long_rounded,
                        label: '주문내역',
                        onTap: () => context.push('/orders'),
                      ),
                      _QuickStatTile(
                        icon: Icons.confirmation_number_outlined,
                        label:
                            '쿠폰${profile != null ? ' (${profile.activeCouponCount})' : ''}',
                        onTap: () => context.push('/coupons'),
                      ),
                      _QuickStatTile(
                        icon: Icons.favorite_border_rounded,
                        label: '찜 목록',
                        onTap: () => context.push('/likes'),
                      ),
                      _QuickStatTile(
                        icon: Icons.rate_review_outlined,
                        label: '내 리뷰',
                        onTap: () => context.push('/my-reviews'),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 14),

            Card(
              child: Column(
                children: [
                  if (auth.isAuthenticated) ...[
                    ListTile(
                      leading: const Icon(Icons.notifications_none_rounded),
                      title: const Text('알림함'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/notifications'),
                    ),
                    const Divider(),
                    if (profile != null && !profile.isSeller) ...[
                      ListTile(
                        leading: const Icon(Icons.storefront_outlined),
                        title: const Text('작가(셀러) 입점 신청'),
                        subtitle: profile.sellerRequested
                            ? const Text('심사 대기 중입니다.')
                            : null,
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push('/seller-apply'),
                      ),
                      const Divider(),
                    ],
                  ],
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('다크 모드'),
                    value: isDark,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) =>
                        ref.read(themeModeProvider.notifier).toggleDark(v),
                  ),
                  if (auth.isAuthenticated) ...[
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.logout_rounded,
                          color: AppColors.heart),
                      title: const Text(
                        '로그아웃',
                        style: TextStyle(color: AppColors.heart),
                      ),
                      onTap: () async {
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('로그아웃되었습니다.')),
                          );
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatTile extends StatelessWidget {
  const _QuickStatTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaryDark),
              const SizedBox(height: 6),
              Text(
                label,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
