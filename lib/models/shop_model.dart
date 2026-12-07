import '../../core/utils/formatters.dart';

class ShopModel {
  const ShopModel({
    required this.id,
    this.image,
    required this.introduction,
    required this.email,
    required this.nickName,
    required this.likes,
  });

  final int id;
  final String? image;
  final String introduction;
  final String email;
  final String nickName;
  final bool likes;

  ShopModel copyWith({bool? likes}) {
    return ShopModel(
      id: id,
      image: image,
      introduction: introduction,
      email: email,
      nickName: nickName,
      likes: likes ?? this.likes,
    );
  }

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    return ShopModel(
      id: parseInt(json['id']),
      image: json['image']?.toString(),
      introduction: json['introduction']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      nickName: json['nickName']?.toString() ?? '',
      likes: json['likes'] == true,
    );
  }
}
