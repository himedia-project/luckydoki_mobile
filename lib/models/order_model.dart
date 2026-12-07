import '../../core/utils/formatters.dart';

class OrderItemModel {
  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.count,
    required this.orderPrice,
    required this.discountPrice,
    this.image,
  });

  final int productId;
  final String productName;
  final int count;
  final int orderPrice;
  final int discountPrice;
  final String? image;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: parseInt(json['productId']),
      productName: json['productName']?.toString() ?? '',
      count: parseInt(json['count'], 1),
      orderPrice: parseInt(json['orderPrice']),
      discountPrice: parseInt(json['discountPrice']),
      image: json['image']?.toString(),
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.orderId,
    required this.orderCode,
    required this.email,
    this.orderDate,
    required this.orderStatus,
    required this.productsPrice,
    required this.totalPrice,
    required this.totalDiscountPrice,
    this.paymentDate,
    required this.paymentStatus,
    this.orderItems = const [],
  });

  final int orderId;
  final String orderCode;
  final String email;
  final String? orderDate;
  final String orderStatus;
  final int productsPrice;
  final int totalPrice;
  final int totalDiscountPrice;
  final String? paymentDate;
  final String paymentStatus;
  final List<OrderItemModel> orderItems;

  bool get isCancelled => orderStatus == 'CANCEL';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['orderItems'];
    final items = <OrderItemModel>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(OrderItemModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return OrderModel(
      orderId: parseInt(json['orderId']),
      orderCode: json['orderCode']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      orderDate: json['orderDate']?.toString(),
      orderStatus: json['orderStatus']?.toString() ?? 'ORDER',
      productsPrice: parseInt(json['productsPrice']),
      totalPrice: parseInt(json['totalPrice']),
      totalDiscountPrice: parseInt(json['totalDiscountPrice']),
      paymentDate: json['paymentDate']?.toString(),
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      orderItems: items,
    );
  }
}
