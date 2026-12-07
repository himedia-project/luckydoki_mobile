import '../../core/utils/formatters.dart';

class TagModel {
  const TagModel({required this.id, required this.name});

  final int id;
  final String name;

  factory TagModel.fromJson(Map<String, dynamic> json) {
    return TagModel(
      id: parseInt(json['id']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.code,
    required this.categoryId,
    required this.categoryAllName,
    required this.categoryName,
    required this.reviewAverage,
    required this.reviewCount,
    required this.likesCount,
    required this.salesCount,
    required this.name,
    required this.price,
    required this.discountPrice,
    required this.discountRate,
    required this.description,
    required this.isNew,
    required this.best,
    required this.event,
    this.shopId,
    required this.shopName,
    this.shopImage,
    required this.stockNumber,
    required this.nickName,
    required this.email,
    required this.uploadFileNames,
    required this.tagList,
    this.createdAt,
    required this.likes,
  });

  final int id;
  final String code;
  final int categoryId;
  final String categoryAllName;
  final String categoryName;
  final double reviewAverage;
  final int reviewCount;
  final int likesCount;
  final int salesCount;
  final String name;
  final int price;
  final int discountPrice;
  final int discountRate;
  final String description;
  final String isNew;
  final String best;
  final String event;
  final int? shopId;
  final String shopName;
  final String? shopImage;
  final int stockNumber;
  final String nickName;
  final String email;
  final List<String> uploadFileNames;
  final List<TagModel> tagList;
  final String? createdAt;
  final bool likes;

  bool get isNewBadge => isNew == 'Y';
  bool get isBestBadge => best == 'Y';
  bool get isEventBadge => event == 'Y';
  String? get thumbnail => uploadFileNames.isNotEmpty ? uploadFileNames.first : null;

  int get effectivePrice => discountPrice > 0 ? discountPrice : price;

  ProductModel copyWith({bool? likes, int? likesCount}) {
    return ProductModel(
      id: id,
      code: code,
      categoryId: categoryId,
      categoryAllName: categoryAllName,
      categoryName: categoryName,
      reviewAverage: reviewAverage,
      reviewCount: reviewCount,
      likesCount: likesCount ?? this.likesCount,
      salesCount: salesCount,
      name: name,
      price: price,
      discountPrice: discountPrice,
      discountRate: discountRate,
      description: description,
      isNew: isNew,
      best: best,
      event: event,
      shopId: shopId,
      shopName: shopName,
      shopImage: shopImage,
      stockNumber: stockNumber,
      nickName: nickName,
      email: email,
      uploadFileNames: uploadFileNames,
      tagList: tagList,
      createdAt: createdAt,
      likes: likes ?? this.likes,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tagList'];
    final List<TagModel> parsedTags = [];
    if (rawTags is List) {
      for (final item in rawTags) {
        if (item is Map<String, dynamic>) {
          parsedTags.add(TagModel.fromJson(item));
        } else if (item is Map) {
          parsedTags.add(TagModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    } else if (json['tags'] is String) {
      for (final token in parseStringList(json['tags'])) {
        parsedTags.add(TagModel(id: 0, name: token));
      }
    }

    final parsedShopId = json['shopId'] != null ? parseInt(json['shopId']) : null;
    final parsedNick = json['nickName']?.toString() ?? '';
    final parsedShopName = json['shopName']?.toString() ?? parsedNick;

    return ProductModel(
      id: parseInt(json['id']),
      code: json['code']?.toString() ?? '',
      categoryId: parseInt(json['categoryId']),
      categoryAllName: json['categoryAllName']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      reviewAverage: parseDouble(json['reviewAverage']),
      reviewCount: parseInt(json['reviewCount']),
      likesCount: parseInt(json['likesCount']),
      salesCount: parseInt(json['salesCount']),
      name: json['name']?.toString() ?? '',
      price: parseInt(json['price']),
      discountPrice: parseInt(json['discountPrice']),
      discountRate: parseInt(json['discountRate']),
      description: json['description']?.toString() ?? '',
      isNew: json['isNew']?.toString() ?? 'N',
      best: json['best']?.toString() ?? 'N',
      event: json['event']?.toString() ?? 'N',
      shopId: parsedShopId,
      shopName: parsedShopName,
      shopImage: json['shopImage']?.toString(),
      stockNumber: parseInt(json['stockNumber']),
      nickName: parsedNick,
      email: json['email']?.toString() ?? '',
      uploadFileNames: parseStringList(json['uploadFileNames']),
      tagList: parsedTags,
      createdAt: json['createdAt']?.toString(),
      likes: json['likes'] == true,
    );
  }
}
