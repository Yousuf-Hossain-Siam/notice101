import '../repositories/notice_repository.dart';

class MarkNoticeAsRead {
  final NoticeRepository repository;
  const MarkNoticeAsRead(this.repository);
  Future<void> call(String id) => repository.markAsRead(id);
}
