import '../entities/notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> getNotices();
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead(List<String> ids);
  Future<Set<String>> getReadIds();
}
