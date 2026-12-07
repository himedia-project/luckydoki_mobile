import '../../core/utils/formatters.dart';
import 'product_model.dart';

class LikedProductModel {
  const LikedProductModel({
    required this.id,
    required this.productId,
    required this.price,
    required this.discountPrice,
    required this.discountRate,
    required this.productName,
    required this.productCode,
    required this.likesCount,
    this.productImageUrl,
    required this.isNew,
    required this.best,
    required this.event,
    required this.likes,
    required this.reviewAverage,
    required this.reviewCount,
  });

  final int id;
  final int productId;
  final int price;
  final int discountPrice;
  final int discountRate;
  final String productName;
  final String productCode;
  final int likesCount;
  final String? productImageUrl;
  final String isNew;
  final String best;
  final String event;
  final bool likes;
  final double reviewAverage;
  final int reviewCount;

  ProductModel toProductModel() {
    return ProductModel(
      id: productId,
      code: productCode,
      categoryId: 0,
      categoryAllName: '',
      categoryName: '',
      reviewAverage: reviewAverage,
      reviewCount: reviewCount,
      likesCount: likesCount,
      salesCount: 0,
      name: productName,
      price: price,
      discountPrice: discountPrice,
      discountRate: discountRate,
      description: '',
      isNew: isNew,
      best: best,
      event: event,
      shopName: 'LuckyDoki',
      stockNumber: 1,
      nickName: '',
      email: '',
      uploadFileNames: productImageUrl != null ? [productImageUrl!] : const [],
      tagList: const [],
      likes: likes,
    );
  }

  factory LikedProductModel.fromJson(Map<String, dynamic> json) {
    return LikedProductModel(
      id: parseInt(json['id']),
      productId: parseInt(json['productId']),
      price: parseInt(json['price']),
      discountPrice: parseInt(json['discountPrice']),
      discountRate: parseInt(json['discountRate']),
      productName: json['productName']?.toString() ?? '',
      productCode: json['productCode']?.toString() ?? '',
      likesCount: parseInt(json['likesCount']),
      productImageUrl: json['productImageUrl']?.toString(),
      isNew: json['isNew']?.toString() ?? 'N',
      best: json['best']?.toString() ?? 'N',
      event: json['event']?.toString() ?? 'N',
      likes: json['likes'] == true,
      reviewAverage: parseDouble(json['reviewAverage']),
      reviewCount: parseInt(json['reviewCount']),
    );
  }
}

class LikedShopModel {
  const LikedShopModel({
    required this.id,
    required this.shopId,
    required this.sellerEmail,
    required this.sellerNickname,
    this.shopImageUrl,
    required this.likes,
  });

  final int id;
  final int shopId;
  final String sellerEmail;
  final String sellerNickname;
  final String? shopImageUrl;
  final bool likes;

  factory LikedShopModel.fromJson(Map<String, dynamic> json) {
    return LikedShopModel(
      id: parseInt(json['id']),
      shopId: parseInt(json['shopId']),
      sellerEmail: json['sellerEmail']?.toString() ?? '',
      sellerNickname: json['sellerNickname']?.toString() ?? '',
      shopImageUrl: json['shopImageUrl']?.toString(),
      likes: json['likes'] == true,
    );
  }
}
