class Notice {
  const Notice({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.category,
    required this.publishedAt,
    required this.isUnread,
    this.attachmentUrl,
  });

  final String id;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String category;
  final String publishedAt;
  final String? attachmentUrl;
  final bool isUnread;

  String titleFor(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  String bodyFor(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;

  Notice copyWith({bool? isUnread}) => Notice(
    id: id,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    category: category,
    publishedAt: publishedAt,
    isUnread: isUnread ?? this.isUnread,
    attachmentUrl: attachmentUrl,
  );
}
