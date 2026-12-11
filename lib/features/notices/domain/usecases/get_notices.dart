import '../entities/notice.dart';
import '../repositories/notice_repository.dart';

class GetNotices {
  final NoticeRepository repository;
  const GetNotices(this.repository);
  Future<List<Notice>> call() => repository.getNotices();
}
