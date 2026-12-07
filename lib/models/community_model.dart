import '../../core/utils/formatters.dart';
import 'product_model.dart';

class CommunityModel {
  const CommunityModel({
    required this.id,
    this.shopId,
    this.authorImage,
    required this.nickName,
    required this.title,
    required this.content,
    this.uploadFileNames = const [],
    this.productDTOs = const [],
    this.tagList = const [],
    this.createdAt,
  });

  final int id;
  final int? shopId;
  final String? authorImage;
  final String nickName;
  final String title;
  final String content;
  final List<String> uploadFileNames;
  final List<ProductModel> productDTOs;
  final List<TagModel> tagList;
  final String? createdAt;

  factory CommunityModel.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['productDTOs'] ?? json['products'];
    final products = <ProductModel>[];
    if (rawProducts is List) {
      for (final item in rawProducts) {
        if (item is Map<String, dynamic>) {
          products.add(ProductModel.fromJson(item));
        } else if (item is Map) {
          products.add(ProductModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final rawTags = json['tagList'];
    final tags = <TagModel>[];
    if (rawTags is List) {
      for (final item in rawTags) {
        if (item is Map) {
          tags.add(TagModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    } else if (json['tags'] is String) {
      for (final token in parseStringList(json['tags'])) {
        tags.add(TagModel(id: 0, name: token));
      }
    }

    return CommunityModel(
      id: parseInt(json['id']),
      shopId: json['shopId'] != null ? parseInt(json['shopId']) : null,
      authorImage: json['authorImage']?.toString(),
      nickName: json['nickName']?.toString() ?? '작성자',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      uploadFileNames: parseStringList(json['uploadFileNames']),
      productDTOs: products,
      tagList: tags,
      createdAt: json['createdAt']?.toString(),
    );
  }
}

class CommunityPageResponse {
  const CommunityPageResponse({
    required this.dtoList,
    required this.current,
    required this.totalPage,
    required this.totalCount,
    required this.next,
    required this.prev,
  });

  final List<CommunityModel> dtoList;
  final int current;
  final int totalPage;
  final int totalCount;
  final bool next;
  final bool prev;

  factory CommunityPageResponse.fromJson(Map<String, dynamic> json) {
    final list = <CommunityModel>[];
    final rawList = json['dtoList'];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map) {
          list.add(CommunityModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return CommunityPageResponse(
      dtoList: list,
      current: parseInt(json['current'], 1),
      totalPage: parseInt(json['totalPage'], 1),
      totalCount: parseInt(json['totalCount']),
      next: json['next'] == true,
      prev: json['prev'] == true,
    );
  }
}
