import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/lucky_image.dart';
import '../../core/widgets/state_views.dart';
import '../auth/auth_provider.dart';
import 'notification_provider.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuth = ref.watch(authProvider).isAuthenticated;
    final notiAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('알림함')),
      body: !isAuth
          ? EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: '로그인이 필요합니다',
              subtitle: '알림 내역을 확인하려면 로그인해주세요.',
              actionLabel: '로그인하기',
              onAction: () => context.push('/login'),
            )
          : notiAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ErrorStateView(
                message: '알림을 불러오지 못했습니다.',
                onRetry: () => ref.invalidate(notificationsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.notifications_none_rounded,
                    title: '새로운 알림이 없습니다.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(notificationsProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final n = items[idx];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.primaryContainer,
                            child: ClipOval(
                              child: LuckyImage(
                                fileName: n.shopImage,
                                width: 44,
                                height: 44,
                                fallbackIcon: Icons.notifications_rounded,
                              ),
                            ),
                          ),
                          title: Text(
                            n.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${n.body}\n${formatDate(n.timestamp)}',
                              style: const TextStyle(height: 1.4),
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
