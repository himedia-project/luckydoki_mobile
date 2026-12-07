import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luckydoki_mobile/core/config/app_env.dart';
import 'package:luckydoki_mobile/core/storage/token_storage.dart';
import 'package:luckydoki_mobile/core/utils/formatters.dart';
import 'package:luckydoki_mobile/features/auth/auth_provider.dart';
import 'package:luckydoki_mobile/main.dart';
import 'package:luckydoki_mobile/models/category_model.dart';
import 'package:luckydoki_mobile/models/event_model.dart';
import 'package:luckydoki_mobile/models/product_model.dart';
import 'package:luckydoki_mobile/repositories/auth_repository.dart';
import 'package:luckydoki_mobile/repositories/category_repository.dart';
import 'package:luckydoki_mobile/repositories/home_repository.dart';
import 'package:dio/dio.dart';

class _FakeHomeRepo extends HomeRepository {
  _FakeHomeRepo() : super(Dio());

  @override
  Future<List<EventModel>> getEvents() async => const [];

  @override
  Future<List<ProductModel>> getProducts({
    String searchKeyword = '',
    String tagIdList = '',
    String excludeIdList = '',
  }) async =>
      const [];

  @override
  Future<List<ProductModel>> getRecommendProducts() async => const [];

  @override
  Future<List<ProductModel>> getRecentlyViewedProducts() async => const [];
}

class _FakeCategoryRepo extends CategoryRepository {
  _FakeCategoryRepo() : super(Dio());

  @override
  Future<List<CategoryModel>> getMainCategories() async => const [];
}

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(super.repo, super.storage);

  @override
  Future<void> restoreSession() async {
    state = const AuthState(isInitialized: true, isAuthenticated: false);
  }
}

void main() {
  group('Formatters & AppEnv', () {
    test('formatPrice formats Korean Won cleanly', () {
      expect(formatPrice(0), '0원');
      expect(formatPrice(19800), '19,800원');
      expect(formatPrice(1234567), '1,234,567원');
    });

    test('AppEnv.imageUrl URL-encodes Korean filenames', () {
      final url = AppEnv.imageUrl('s_abc-티모.jpg');
      expect(url, isNotNull);
      expect(url, contains('/api/image/view2/s_abc-%ED%8B%B0%EB%AA%A8.jpg'));
      expect(AppEnv.imageUrl('https://example.com/a.jpg'),
          'https://example.com/a.jpg');
      expect(AppEnv.imageUrl(''), isNull);
    });
  });

  group('ProductModel defensive parsing', () {
    test('parses Elasticsearch string id, string tags, and list images', () {
      final product = ProductModel.fromJson({
        'id': '42',
        'name': '실버 웨이브 링',
        'price': 21000,
        'discountPrice': 19800,
        'discountRate': 5,
        'isNew': 'N',
        'best': 'Y',
        'event': 'N',
        'uploadFileNames': ['a.jpg', 'b.jpg'],
        'tags': '은반지 실버링 선물',
      });

      expect(product.id, 42);
      expect(product.isBestBadge, isTrue);
      expect(product.isNewBadge, isFalse);
      expect(product.uploadFileNames, ['a.jpg', 'b.jpg']);
      expect(product.tagList.map((e) => e.name), ['은반지', '실버링', '선물']);
    });

    test('parses community productDTO space-separated uploadFileNames', () {
      final product = ProductModel.fromJson({
        'id': 1,
        'name': '테스트 상품',
        'price': 10000,
        'discountPrice': 10000,
        'discountRate': 0,
        'uploadFileNames': 'img1.jpg img2.jpg img3.jpg',
      });

      expect(product.uploadFileNames, ['img1.jpg', 'img2.jpg', 'img3.jpg']);
      expect(product.thumbnail, 'img1.jpg');
    });
  });

  testWidgets('LuckyDokiApp renders bottom navigation shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(_FakeHomeRepo()),
          categoryRepositoryProvider.overrideWithValue(_FakeCategoryRepo()),
          authProvider.overrideWith(
            (ref) => _FakeAuthNotifier(
              ref.read(authRepositoryProvider),
              ref.read(tokenStorageProvider),
            ),
          ),
        ],
        child: const LuckyDokiApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('홈'), findsOneWidget);
    expect(find.text('카테고리'), findsOneWidget);
    expect(find.text('검색'), findsOneWidget);
    expect(find.text('커뮤니티'), findsOneWidget);
    expect(find.text('마이'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
