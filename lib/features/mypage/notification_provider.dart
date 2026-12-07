import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/notification_model.dart';
import '../../repositories/likes_notification_repository.dart';
import '../auth/auth_provider.dart';

final notificationsProvider =
    FutureProvider<List<NotificationModel>>((ref) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated) return const [];
  return ref.watch(likesNotificationRepositoryProvider).getNotifications();
});

final notificationCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).maybeWhen(
        data: (list) => list.length,
        orElse: () => 0,
      );
});
