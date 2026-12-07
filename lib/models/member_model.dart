import '../../core/utils/formatters.dart';

class LoginResponse {
  const LoginResponse({
    required this.email,
    required this.nickName,
    required this.roles,
    required this.accessToken,
    this.refreshToken,
    required this.active,
  });

  final String email;
  final String nickName;
  final List<String> roles;
  final String accessToken;
  final String? refreshToken;
  final String active;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final roles = rawRoles is List
        ? rawRoles.map((e) => e.toString()).toList()
        : const <String>[];
    return LoginResponse(
      email: json['email']?.toString() ?? '',
      nickName: json['nickName']?.toString() ?? '',
      roles: roles,
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString(),
      active: json['active']?.toString() ?? 'Y',
    );
  }
}

class MemberProfile {
  const MemberProfile({
    required this.email,
    this.phone,
    required this.nickName,
    this.profileImage,
    required this.roleName,
    this.shopId,
    this.shopImage,
    required this.sellerRequested,
    required this.activeCouponCount,
    this.monthlySales,
    this.monthlyPurchase,
    this.reviewCount,
  });

  final String email;
  final String? phone;
  final String nickName;
  final String? profileImage;
  final String roleName;
  final int? shopId;
  final String? shopImage;
  final bool sellerRequested;
  final int activeCouponCount;
  final int? monthlySales;
  final int? monthlyPurchase;
  final int? reviewCount;

  bool get isSeller => roleName.contains('SELLER');

  factory MemberProfile.fromJson(Map<String, dynamic> json) {
    return MemberProfile(
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      nickName: json['nickName']?.toString() ?? '',
      profileImage: json['profileImage']?.toString(),
      roleName: json['roleName']?.toString() ?? 'USER',
      shopId: json['shopId'] != null ? parseInt(json['shopId']) : null,
      shopImage: json['shopImage']?.toString(),
      sellerRequested: json['sellerRequested'] == true,
      activeCouponCount: parseInt(json['activeCouponCount']),
      monthlySales:
          json['monthlySales'] != null ? parseInt(json['monthlySales']) : null,
      monthlyPurchase: json['monthlyPurchase'] != null
          ? parseInt(json['monthlyPurchase'])
          : null,
      reviewCount:
          json['reviewCount'] != null ? parseInt(json['reviewCount']) : null,
    );
  }
}
