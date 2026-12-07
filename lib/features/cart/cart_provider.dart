import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/cart_item_model.dart';
import '../../repositories/cart_order_repository.dart';
import '../auth/auth_provider.dart';

final cartProvider =
    StateNotifierProvider<CartNotifier, AsyncValue<List<CartItemModel>>>((ref) {
  final repo = ref.watch(cartOrderRepositoryProvider);
  final auth = ref.watch(authProvider);
  return CartNotifier(repo, auth.isAuthenticated);
});

final cartCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.maybeWhen(
    data: (items) => items.fold(0, (sum, item) => sum + item.qty),
    orElse: () => 0,
  );
});

class CartNotifier extends StateNotifier<AsyncValue<List<CartItemModel>>> {
  CartNotifier(this._repo, this._isAuthenticated)
      : super(const AsyncValue.data([])) {
    if (_isAuthenticated) {
      load();
    }
  }

  final CartOrderRepository _repo;
  final bool _isAuthenticated;

  Future<void> load() async {
    if (!_isAuthenticated) {
      state = const AsyncValue.data([]);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final items = await _repo.getCartItems();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addItem(int productId, int qty) async {
    await _repo.addCartItem(productId, qty);
    await load();
  }

  Future<void> updateQty(int cartItemId, int qty) async {
    if (qty < 1) return;
    await _repo.changeQty(cartItemId, qty);
    final current = state.valueOrNull ?? [];
    state = AsyncValue.data([
      for (final item in current)
        if (item.cartItemId == cartItemId) item.copyWith(qty: qty) else item,
    ]);
  }

  Future<void> removeItem(int cartItemId) async {
    await _repo.deleteCartItem(cartItemId);
    final current = state.valueOrNull ?? [];
    state = AsyncValue.data(
      current.where((e) => e.cartItemId != cartItemId).toList(),
    );
  }

  Future<void> removeSelected(List<int> cartItemIds) async {
    if (cartItemIds.isEmpty) return;
    await _repo.deleteSelected(cartItemIds);
    final idSet = cartItemIds.toSet();
    final current = state.valueOrNull ?? [];
    state = AsyncValue.data(
      current.where((e) => !idSet.contains(e.cartItemId)).toList(),
    );
  }
}
