import '../../core/utils/formatters.dart';

class CommentModel {
  const CommentModel({
    required this.id,
    required this.nickName,
    this.profileImage,
    required this.content,
    this.createdAt,
  });

  final int id;
  final String nickName;
  final String? profileImage;
  final String content;
  final String? createdAt;

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: parseInt(json['id']),
      nickName: json['nickName']?.toString() ?? '',
      profileImage: json['profileImage']?.toString(),
      content: json['content']?.toString() ?? '',
      createdAt: json['createdAt']?.toString(),
    );
  }
}
