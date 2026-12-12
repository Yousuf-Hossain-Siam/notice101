import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'mock API implements list, unread filter, saves, and one-shot failures',
    () async {
      final api = MockNoticeApi(loadDelay: Duration.zero);
      final all = await api.fetchNotices();
      expect(all['server_time'], isA<String>());
      expect((all['notices'] as List).length, 12);

      final unread = await api.fetchNotices(unreadOnly: true);
      expect((unread['notices'] as List).length, 4);

      api.failNextSaveOnce();
      await expectLater(api.markAsRead('n_001'), throwsA(isA<DioException>()));
      await api.markAsRead('n_001');
      final afterRead = await api.fetchNotices(unreadOnly: true);
      expect(
        (afterRead['notices'] as List).any(
          (notice) => (notice as Map)['id'] == 'n_001',
        ),
        isFalse,
      );

      api.failNextLoadOnce();
      await expectLater(api.fetchNotices(), throwsA(isA<DioException>()));
      expect((await api.fetchNotices())['notices'], isA<List>());

      api.returnEmptyNextLoadOnce();
      expect((await api.fetchNotices())['notices'], isEmpty);
      expect((await api.fetchNotices())['notices'], hasLength(12));

      await api.markAllAsRead();
      expect((await api.fetchNotices(unreadOnly: true))['notices'], isEmpty);
    },
  );

  test('mock API keeps the loading delay at five seconds', () async {
    final api = MockNoticeApi();
    final stopwatch = Stopwatch()..start();
    await api.fetchNotices();

    expect(stopwatch.elapsed, greaterThanOrEqualTo(const Duration(seconds: 5)));
  });

  test('read state survives repository recreation', () async {
    final firstRepository = NoticeRepositoryImpl(
      MockNoticeApi(loadDelay: Duration.zero),
    );
    await firstRepository.markAsRead('n_001');

    final restartedRepository = NoticeRepositoryImpl(
      MockNoticeApi(loadDelay: Duration.zero),
    );
    final notices = await restartedRepository.getNotices();
    final savedNotice = notices.singleWhere((notice) => notice.id == 'n_001');

    expect(savedNotice.isUnread, isFalse);
    expect(await restartedRepository.getReadIds(), contains('n_001'));
  });

  test('repository exposes bilingual notice copy', () async {
    final repository = NoticeRepositoryImpl(
      MockNoticeApi(loadDelay: Duration.zero),
    );
    final notice = (await repository.getNotices()).first;

    expect(notice.titleFor('en'), 'Class rescheduled');
    expect(notice.titleFor('bn'), 'ক্লাসের সময় পরিবর্তন');
    expect(
      notice.bodyFor('bn'),
      'আগামীকালের গণিত ক্লাস বিকেল ৪টার বদলে ৫টায় হবে।',
    );
  });

  test('failed API save does not leave a persisted read flag', () async {
    final api = MockNoticeApi(loadDelay: Duration.zero)..failNextSaveOnce();
    final repository = NoticeRepositoryImpl(api);

    await expectLater(
      repository.markAsRead('n_001'),
      throwsA(isA<DioException>()),
    );
    expect(await repository.getReadIds(), isEmpty);

    await repository.markAsRead('n_001');
    expect(await repository.getReadIds(), contains('n_001'));
  });

  test('single-read save failure rolls back and retry succeeds', () async {
    final repository = _TestNoticeRepository()..failNextSave = true;
    final container = _makeContainer(repository);
    addTearDown(container.dispose);
    await container.read(noticeControllerProvider.future);

    final controller = container.read(noticeControllerProvider.notifier);
    final saving = controller.markAsRead('n_001');
    expect(_notice(container, 'n_001').isUnread, isFalse);
    expect(await saving, isFalse);
    expect(_notice(container, 'n_001').isUnread, isTrue);

    expect(await controller.markAsRead('n_001'), isTrue);
    expect(_notice(container, 'n_001').isUnread, isFalse);
  });

  test('mark-all save failure rolls back the full unread set', () async {
    final repository = _TestNoticeRepository()..failNextSave = true;
    final container = _makeContainer(repository);
    addTearDown(container.dispose);
    await container.read(noticeControllerProvider.future);

    final controller = container.read(noticeControllerProvider.notifier);
    final saving = controller.markAllAsRead();
    expect(
      container.read(noticeControllerProvider).value!.any((n) => n.isUnread),
      isFalse,
    );
    expect(await saving, isFalse);
    expect(
      container.read(noticeControllerProvider).value!.where((n) => n.isUnread),
      hasLength(4),
    );
  });

  test('load failure is exposed as error and refresh can recover', () async {
    final repository = _TestNoticeRepository()..failNextLoad = true;
    final container = _makeContainer(repository);
    addTearDown(container.dispose);

    await expectLater(
      container.read(noticeControllerProvider.future),
      throwsA(isA<StateError>()),
    );
    expect(container.read(noticeControllerProvider).hasError, isTrue);

    await container.read(noticeControllerProvider.notifier).refresh();
    expect(container.read(noticeControllerProvider).hasValue, isTrue);
  });
}

ProviderContainer _makeContainer(NoticeRepository repository) =>
    ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );

Notice _notice(ProviderContainer container, String id) => container
    .read(noticeControllerProvider)
    .requireValue
    .singleWhere((notice) => notice.id == id);

class _TestNoticeRepository implements NoticeRepository {
  static const _notices = [
    Notice(
      id: 'n_001',
      titleEn: 'Class rescheduled',
      titleBn: 'ক্লাসের সময় পরিবর্তন',
      bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM.",
      bodyBn: 'আগামীকালের গণিত ক্লাস বিকেল ৪টার বদলে ৫টায় হবে।',
      category: 'classes',
      publishedAt: '09:45:00',
      isUnread: true,
    ),
    Notice(
      id: 'n_002',
      titleEn: 'Exam reminder',
      titleBn: 'পরীক্ষার অনুস্মারক',
      bodyEn: 'The exam begins tomorrow.',
      bodyBn: 'পরীক্ষা আগামীকাল শুরু হবে।',
      category: 'exams',
      publishedAt: '10:00:00',
      isUnread: true,
    ),
    Notice(
      id: 'n_003',
      titleEn: 'Class update',
      titleBn: 'ক্লাসের আপডেট',
      bodyEn: 'A new class has been scheduled.',
      bodyBn: 'নতুন একটি ক্লাসের সময় নির্ধারণ করা হয়েছে।',
      category: 'classes',
      publishedAt: '11:00:00',
      isUnread: true,
    ),
    Notice(
      id: 'n_004',
      titleEn: 'School notice',
      titleBn: 'স্কুলের নোটিশ',
      bodyEn: 'Please check the school notice board.',
      bodyBn: 'স্কুলের নোটিশ বোর্ড দেখে নিন।',
      category: 'general',
      publishedAt: '12:00:00',
      isUnread: true,
    ),
  ];

  List<Notice> _items = _notices;
  final Set<String> _readIds = {};
  bool failNextLoad = false;
  bool failNextSave = false;

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async {
    if (failNextLoad) {
      failNextLoad = false;
      throw StateError('Test load failure');
    }
    return _items
        .map(
          (notice) => notice.copyWith(
            isUnread: notice.isUnread && !_readIds.contains(notice.id),
          ),
        )
        .where((notice) => !unreadOnly || notice.isUnread)
        .toList();
  }

  @override
  Future<void> markAsRead(String id) async {
    await _save();
    _readIds.add(id);
    _items = _items
        .map(
          (notice) =>
              notice.id == id ? notice.copyWith(isUnread: false) : notice,
        )
        .toList();
  }

  @override
  Future<void> markAllAsRead(List<String> ids) async {
    await _save();
    _readIds.addAll(ids);
    _items = _items.map((notice) => notice.copyWith(isUnread: false)).toList();
  }

  @override
  Future<Set<String>> getReadIds() async => Set<String>.of(_readIds);

  Future<void> _save() async {
    await Future<void>.delayed(Duration.zero);
    if (failNextSave) {
      failNextSave = false;
      throw StateError('Test save failure');
    }
  }
}
