import '../../core/utils/formatters.dart';

class CouponModel {
  const CouponModel({
    required this.id,
    required this.code,
    required this.name,
    required this.content,
    required this.minimumUsageAmount,
    required this.discountPrice,
    this.startDate,
    this.endDate,
    required this.status,
  });

  final int id;
  final String code;
  final String name;
  final String content;
  final int minimumUsageAmount;
  final int discountPrice;
  final String? startDate;
  final String? endDate;
  final String status;

  bool get isUsable => status == 'ISSUED';

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: parseInt(json['id']),
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      minimumUsageAmount: parseInt(json['minimumUsageAmount']),
      discountPrice: parseInt(json['discountPrice']),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      status: json['status']?.toString() ?? 'ISSUED',
    );
  }
}
