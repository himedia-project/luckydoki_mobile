import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

/// Persists mobile JWT tokens & basic user identity in FlutterSecureStorage.
class TokenStorage {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _emailKey = 'member_email';
  static const _nickNameKey = 'member_nickname';
  static const _rolesKey = 'member_roles';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
    required String email,
    String? nickName,
    List<String> roles = const [],
  }) async {
    await _storage.write(key: _accessKey, value: accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: _refreshKey, value: refreshToken);
    }
    await _storage.write(key: _emailKey, value: email);
    if (nickName != null) {
      await _storage.write(key: _nickNameKey, value: nickName);
    }
    await _storage.write(key: _rolesKey, value: jsonEncode(roles));
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);
  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);
  Future<String?> readEmail() => _storage.read(key: _emailKey);
  Future<String?> readNickName() => _storage.read(key: _nickNameKey);

  Future<List<String>> readRoles() async {
    final raw = await _storage.read(key: _rolesKey);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded.map((e) => e.toString()).toList();
    }
    return const [];
  }

  Future<void> clearAll() => _storage.deleteAll();
}
