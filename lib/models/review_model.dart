import '../../core/utils/formatters.dart';

class ReviewModel {
  const ReviewModel({
    required this.rating,
    required this.nickname,
    this.shopId,
    required this.productId,
    required this.productName,
    required this.content,
    this.imageName,
    this.shopImage,
    this.profileImage,
    this.createdAt,
  });

  final double rating;
  final String nickname;
  final int? shopId;
  final int productId;
  final String productName;
  final String content;
  final String? imageName;
  final String? shopImage;
  final String? profileImage;
  final String? createdAt;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      rating: parseDouble(json['rating']),
      nickname: json['nickname']?.toString() ?? '익명',
      shopId: json['shopId'] != null ? parseInt(json['shopId']) : null,
      productId: parseInt(json['productId']),
      productName: json['productName']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      imageName: json['imageName']?.toString(),
      shopImage: json['shopImage']?.toString(),
      profileImage: json['profileImage']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }
}
