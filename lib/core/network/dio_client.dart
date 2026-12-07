import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_env.dart';
import '../storage/token_storage.dart';

/// Callback triggered when token refresh fails and the user must re-authenticate.
final sessionExpiredSignalProvider = StateProvider<int>((ref) => 0);

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(tokenStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: '${AppEnv.baseUrl}/api',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );

  // Separate bare Dio without interceptors for refresh requests.
  final refreshDio = Dio(
    BaseOptions(
      baseUrl: '${AppEnv.baseUrl}/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Completer<String?>? refreshCompleter;

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (err, handler) async {
        final responseData = err.response?.data;
        final isAccessTokenError = responseData is Map &&
            responseData['error'] == 'ERROR_ACCESS_TOKEN';
        final isUnauthorized = err.response?.statusCode == 401;
        final alreadyRetried = err.requestOptions.extra['retried'] == true;

        if ((isAccessTokenError || isUnauthorized) && !alreadyRetried) {
          final refreshToken = await storage.readRefreshToken();
          if (refreshToken != null && refreshToken.isNotEmpty) {
            try {
              String? newAccessToken;
              if (refreshCompleter != null) {
                newAccessToken = await refreshCompleter!.future;
              } else {
                refreshCompleter = Completer<String?>();
                try {
                  final res = await refreshDio.get<Map<String, dynamic>>(
                    '/member/refresh',
                    queryParameters: {'clientType': 'mobile'},
                    options: Options(headers: {'Refresh-Token': refreshToken}),
                  );
                  final data = res.data ?? {};
                  final access = data['accessToken']?.toString();
                  final nextRefresh = data['refreshToken']?.toString();
                  final email = data['email']?.toString() ??
                      (await storage.readEmail()) ??
                      '';
                  final nick = data['nickName']?.toString() ??
                      await storage.readNickName();
                  final rolesRaw = data['roles'];
                  final roles = rolesRaw is List
                      ? rolesRaw.map((e) => e.toString()).toList()
                      : await storage.readRoles();

                  if (access != null && access.isNotEmpty) {
                    await storage.saveSession(
                      accessToken: access,
                      refreshToken: nextRefresh ?? refreshToken,
                      email: email,
                      nickName: nick,
                      roles: roles,
                    );
                    newAccessToken = access;
                  }
                  refreshCompleter?.complete(newAccessToken);
                } catch (e) {
                  refreshCompleter?.complete(null);
                  rethrow;
                } finally {
                  refreshCompleter = null;
                }
              }

              if (newAccessToken != null && newAccessToken.isNotEmpty) {
                final options = err.requestOptions;
                options.extra['retried'] = true;
                options.headers['Authorization'] = 'Bearer $newAccessToken';
                final retried = await dio.fetch(options);
                return handler.resolve(retried);
              }
            } catch (_) {
              await storage.clearAll();
              ref.read(sessionExpiredSignalProvider.notifier).state++;
            }
          }
        }
        handler.next(err);
      },
    ),
  );

  return dio;
});

String extractApiError(Object error, [String fallback = '요청 처리 중 오류가 발생했습니다.']) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      if (data['message'] != null) return data['message'].toString();
      if (data['error'] != null) return data['error'].toString();
    } else if (data is String && data.trim().isNotEmpty && data.length < 200) {
      return data.trim();
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.connectionError) {
      return '서버에 연결할 수 없습니다. 백엔드 실행 상태를 확인해주세요.';
    }
  }
  return fallback;
}
