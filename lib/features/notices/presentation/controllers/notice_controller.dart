import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../providers/notice_providers.dart';

part 'notice_controller.g.dart';

@Riverpod(keepAlive: true)
class NoticeController extends _$NoticeController {
  final Set<String> _markingIds = <String>{};
  bool _markAllInProgress = false;

  @override
  Future<List<Notice>> build() async =>
      ref.watch(noticeRepositoryProvider).getNotices();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(noticeRepositoryProvider).getNotices(),
    );
  }

  Future<bool> markAsRead(String id) async {
    if (_markingIds.contains(id) || _markAllInProgress) return true;

    final previous = state.value;
    if (previous == null) return false;
    if (previous.every((notice) => notice.id != id || !notice.isUnread)) {
      return true;
    }

    _markingIds.add(id);
    state = AsyncData(
      previous
          .map(
            (notice) =>
                notice.id == id ? notice.copyWith(isUnread: false) : notice,
          )
          .toList(),
    );
    try {
      await ref.read(noticeRepositoryProvider).markAsRead(id);
      return true;
    } catch (_) {
      state = AsyncData(previous);
      return false;
    } finally {
      _markingIds.remove(id);
    }
  }

  Future<bool> markAllAsRead() async {
    if (_markAllInProgress) return true;

    final previous = state.value;
    if (previous == null) return false;
    if (!previous.any((notice) => notice.isUnread)) return true;
    final unreadIds = previous
        .where((notice) => notice.isUnread)
        .map((notice) => notice.id)
        .toList();
    _markAllInProgress = true;
    state = AsyncData(
      previous.map((notice) => notice.copyWith(isUnread: false)).toList(),
    );
    try {
      await ref.read(noticeRepositoryProvider).markAllAsRead(unreadIds);
      return true;
    } catch (_) {
      state = AsyncData(previous);
      return false;
    } finally {
      _markAllInProgress = false;
    }
  }
}

@Riverpod(keepAlive: true)
class NoticeFilter extends _$NoticeFilter {
  @override
  String build() => 'all';
  void setFilter(String value) => state = value;
}

@Riverpod(keepAlive: true)
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() => null;
  void toggle(String id) => state = state == id ? null : id;
}
