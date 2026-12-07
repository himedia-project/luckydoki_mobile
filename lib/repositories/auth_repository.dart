import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../models/member_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioProvider));
});

class AuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;

  Future<LoginResponse> login(String email, String password) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/member/login',
      queryParameters: {'clientType': 'mobile'},
      data: {'email': email, 'password': password},
    );
    return LoginResponse.fromJson(res.data ?? {});
  }

  Future<void> logout() async {
    await _dio.post(
      '/member/logout',
      queryParameters: {'clientType': 'mobile'},
    );
  }

  Future<MemberProfile> getMyProfile() async {
    final res = await _dio.get<Map<String, dynamic>>('/member/me');
    return MemberProfile.fromJson(res.data ?? {});
  }

  Future<MemberProfile> updateMyProfile({
    required String nickName,
    required String phone,
    String? filePath,
  }) async {
    final formData = FormData.fromMap({
      'nickName': nickName,
      'phone': phone,
      if (filePath != null && filePath.isNotEmpty)
        'file': await MultipartFile.fromFile(filePath),
    });
    final res = await _dio.put<Map<String, dynamic>>(
      '/member/me',
      data: formData,
    );
    return MemberProfile.fromJson(res.data ?? {});
  }

  Future<bool> checkEmail(String email) async {
    final res = await _dio.get<dynamic>('/member/check-email/$email');
    return res.data == true;
  }

  Future<void> sendPhoneCode(String phone) async {
    await _dio.post('/phone/send', data: {'phone': phone});
  }

  Future<void> verifyPhoneCode(String phone, String code) async {
    await _dio.post('/phone/verify', data: {'phone': phone, 'code': code});
  }

  Future<void> join({
    required String email,
    required String nickName,
    required String password,
    required String phone,
    required String verificationCode,
  }) async {
    await _dio.post('/member/join', data: {
      'email': email,
      'nickName': nickName,
      'password': password,
      'phone': phone,
      'verificationCode': verificationCode,
    });
  }

  Future<void> upgradeToSeller({
    required String introduction,
    String? imagePath,
  }) async {
    final formData = FormData.fromMap({
      'introduction': introduction,
      if (imagePath != null && imagePath.isNotEmpty)
        'profileImage': await MultipartFile.fromFile(imagePath),
    });
    await _dio.post('/member/upgrade-to-seller', data: formData);
  }
}
