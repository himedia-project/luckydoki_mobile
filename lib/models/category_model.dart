import '../../core/utils/formatters.dart';

class CategoryModel {
  const CategoryModel({
    required this.categoryId,
    required this.name,
    this.logo,
  });

  final int categoryId;
  final String name;
  final String? logo;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: parseInt(json['categoryId']),
      name: json['name']?.toString() ?? '',
      logo: json['logo']?.toString(),
    );
  }
}
