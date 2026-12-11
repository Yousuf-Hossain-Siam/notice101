import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/mock_notice_api.dart';
import '../../data/repositories/notice_repository_impl.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../controllers/notice_controller.dart';

final mockNoticeApiProvider = Provider<MockNoticeApi>((ref) => MockNoticeApi());
final noticeRepositoryProvider = Provider<NoticeRepository>(
  (ref) => NoticeRepositoryImpl(ref.watch(mockNoticeApiProvider)),
);
final noticeControllerProvider =
    AsyncNotifierProvider<NoticeController, List<Notice>>(NoticeController.new);
final noticeFilterProvider = NotifierProvider<NoticeFilterNotifier, String>(
  NoticeFilterNotifier.new,
);
final expandedNoticeProvider =
    NotifierProvider<ExpandedNoticeNotifier, String?>(
      ExpandedNoticeNotifier.new,
    );
