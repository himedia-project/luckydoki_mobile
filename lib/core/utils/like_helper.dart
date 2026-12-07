import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/mypage/likes_provider.dart';

Future<void> toggleProductLikeWithAuth(
  BuildContext context,
  WidgetRef ref,
  int productId,
) async {
  final isAuth = ref.read(authProvider).isAuthenticated;
  if (!isAuth) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('찜하기는 로그인 후 이용할 수 있습니다.'),
        action: SnackBarAction(
          label: '로그인',
          onPressed: () => context.push('/login'),
        ),
      ),
    );
    return;
  }
  await ref.read(likedProductIdsProvider.notifier).toggle(productId);
}
