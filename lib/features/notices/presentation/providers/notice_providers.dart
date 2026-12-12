import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/mock_notice_api.dart';
import '../../data/repositories/notice_repository_impl.dart';
import '../../domain/repositories/notice_repository.dart';

part 'notice_providers.g.dart';

@Riverpod(keepAlive: true)
MockNoticeApi mockNoticeApi(Ref ref) => MockNoticeApi();

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) =>
    NoticeRepositoryImpl(ref.watch(mockNoticeApiProvider));
