import '../repositories/notice_repository.dart';

class MarkAllNoticesAsRead {
  final NoticeRepository repository;
  const MarkAllNoticesAsRead(this.repository);
  Future<void> call(List<String> ids) => repository.markAllAsRead(ids);
}
