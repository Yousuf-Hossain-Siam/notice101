import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/localization/localization_service.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('opening a notice marks it read without losing its content', () {
    const notice = Notice(
      id: 'exam-routine',
      title: 'Exam routine published',
      body: 'Final exams begin next week.',
      category: 'Exams',
      timeLabel: '2 h ago',
      icon: 'exam',
      isUnread: true,
    );

    final readNotice = notice.copyWith(isUnread: false);

    expect(readNotice.isUnread, isFalse);
    expect(readNotice.title, notice.title);
    expect(readNotice.body, notice.body);
  });

  test('mock save failure does not persist the read state', () async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferences.getInstance();
    final repository = NoticeRepositoryImpl(MockNoticeApi());

    repository.failNextSaveOnce();

    await expectLater(
      repository.markAsRead('exam-routine'),
      throwsA(isA<Exception>()),
    );

    expect(await repository.getReadIds(), isEmpty);

    await repository.markAsRead('exam-routine');
    expect(await repository.getReadIds(), contains('exam-routine'));
  });

  testWidgets('mock API displays notices after the loading delay', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferences.getInstance();
    await EasyLocalization.ensureInitialized();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: LocalizationService.supportedLocales,
        path: LocalizationService.path,
        fallbackLocale: LocalizationService.fallbackLocale,
        child: const ProviderScope(child: Notice101App()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const ValueKey('notice-skeleton')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 4850));
    expect(find.byKey(const ValueKey('notice-skeleton')), findsOneWidget);
    expect(find.text('No notices yet'), findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('Exam routine published'), findsOneWidget);
  });
}
