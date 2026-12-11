import '../../domain/entities/notice.dart';

class NoticeModel {
  final String id, title, body, category, timeLabel, icon;
  final bool isUnread;

  const NoticeModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timeLabel,
    required this.icon,
    required this.isUnread,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) => NoticeModel(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    category: json['category'] as String,
    timeLabel: json['timeLabel'] as String,
    icon: json['icon'] as String,
    isUnread: json['isUnread'] as bool,
  );

  Notice toEntity() => Notice(
    id: id,
    title: title,
    body: body,
    category: category,
    timeLabel: timeLabel,
    icon: icon,
    isUnread: isUnread,
  );
}
