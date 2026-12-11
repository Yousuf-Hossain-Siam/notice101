import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/notice.dart';
import '../providers/notice_providers.dart';

class NoticeController extends AsyncNotifier<List<Notice>> {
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

class NoticeFilterNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void setFilter(String value) => state = value;
}

class ExpandedNoticeNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void toggle(String id) => state = state == id ? null : id;
}
