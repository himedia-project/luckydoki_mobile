import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/likes_notification_repository.dart';
import '../auth/auth_provider.dart';

/// Tracks liked product IDs globally so heart buttons stay synced across tabs.
final likedProductIdsProvider =
    StateNotifierProvider<LikedProductIdsNotifier, Set<int>>((ref) {
  final repo = ref.watch(likesNotificationRepositoryProvider);
  final auth = ref.watch(authProvider);
  return LikedProductIdsNotifier(repo, auth.isAuthenticated);
});

class LikedProductIdsNotifier extends StateNotifier<Set<int>> {
  LikedProductIdsNotifier(this._repo, this._isAuthenticated)
      : super(const {}) {
    if (_isAuthenticated) {
      refresh();
    }
  }

  final LikesNotificationRepository _repo;
  final bool _isAuthenticated;

  Future<void> refresh() async {
    if (!_isAuthenticated) {
      state = const {};
      return;
    }
    try {
      final list = await _repo.getLikedProducts();
      state = list.map((e) => e.productId).toSet();
    } catch (_) {}
  }

  Future<bool> toggle(int productId) async {
    if (!_isAuthenticated) return false;
    final next = Set<int>.from(state);
    final wasLiked = next.contains(productId);
    if (wasLiked) {
      next.remove(productId);
    } else {
      next.add(productId);
    }
    state = next;
    try {
      await _repo.toggleProductLike(productId);
      return true;
    } catch (_) {
      // Revert on failure
      state = Set<int>.from(state)
        ..let((s) => wasLiked ? s.add(productId) : s.remove(productId));
      return false;
    }
  }
}

extension _SetExt<T> on Set<T> {
  void let(void Function(Set<T>) fn) => fn(this);
}
