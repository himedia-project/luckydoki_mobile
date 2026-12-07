import '../../core/utils/formatters.dart';

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.content,
    this.image,
    this.startAt,
    this.endAt,
  });

  final int id;
  final String title;
  final String content;
  final String? image;
  final String? startAt;
  final String? endAt;

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: parseInt(json['id']),
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      image: json['image']?.toString(),
      startAt: json['startAt']?.toString(),
      endAt: json['endAt']?.toString(),
    );
  }
}
