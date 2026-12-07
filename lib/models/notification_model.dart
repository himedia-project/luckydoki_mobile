class NotificationModel {
  const NotificationModel({
    this.shopImage,
    required this.title,
    required this.body,
    required this.type,
    this.targetEmail,
    this.timestamp,
  });

  final String? shopImage;
  final String title;
  final String body;
  final String type;
  final String? targetEmail;
  final String? timestamp;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      shopImage: json['shopImage']?.toString(),
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      targetEmail: json['targetEmail']?.toString(),
      timestamp: json['timestamp']?.toString(),
    );
  }
}
