import '../../core/utils/formatters.dart';
import 'product_model.dart';

class CartItemModel {
  const CartItemModel({
    required this.cartItemId,
    required this.productId,
    required this.productName,
    required this.qty,
    required this.price,
    required this.discountPrice,
    required this.discountRate,
    this.imageName,
    this.tagList = const [],
  });

  final int cartItemId;
  final int productId;
  final String productName;
  final int qty;
  final int price;
  final int discountPrice;
  final int discountRate;
  final String? imageName;
  final List<TagModel> tagList;

  int get effectivePrice => discountPrice > 0 ? discountPrice : price;
  int get lineOriginalTotal => price * qty;
  int get lineFinalTotal => effectivePrice * qty;

  CartItemModel copyWith({int? qty}) {
    return CartItemModel(
      cartItemId: cartItemId,
      productId: productId,
      productName: productName,
      qty: qty ?? this.qty,
      price: price,
      discountPrice: discountPrice,
      discountRate: discountRate,
      imageName: imageName,
      tagList: tagList,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tagList'];
    final List<TagModel> parsedTags = [];
    if (rawTags is List) {
      for (final item in rawTags) {
        if (item is Map) {
          parsedTags.add(TagModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return CartItemModel(
      cartItemId: parseInt(json['cartItemId']),
      productId: parseInt(json['productId']),
      productName: json['productName']?.toString() ?? '',
      qty: parseInt(json['qty'], 1),
      price: parseInt(json['price']),
      discountPrice: parseInt(json['discountPrice']),
      discountRate: parseInt(json['discountRate']),
      imageName: json['imageName']?.toString(),
      tagList: parsedTags,
    );
  }
}
