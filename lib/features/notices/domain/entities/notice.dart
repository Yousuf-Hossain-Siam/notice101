class Notice {
  final String id;
  final String title;
  final String body;
  final String category;
  final String timeLabel;
  final String icon;
  final bool isUnread;

  const Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timeLabel,
    required this.icon,
    required this.isUnread,
  });

  Notice copyWith({bool? isUnread}) => Notice(
    id: id,
    title: title,
    body: body,
    category: category,
    timeLabel: timeLabel,
    icon: icon,
    isUnread: isUnread ?? this.isUnread,
  );
}
