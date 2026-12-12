import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/mock_notice_api.dart';
import '../models/notice_model.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this.api);

  static const _readKey = 'notice_read_ids';
  final MockNoticeApi api;

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async {
    final readIds = await getReadIds();
    final response = await api.fetchNotices(unreadOnly: unreadOnly);
    final rawNotices = response['notices'] as List<dynamic>;
    final notices = rawNotices.map((item) {
      final model = NoticeModel.fromJson(item as Map<String, dynamic>);
      final notice = model.toEntity();
      return notice.copyWith(
        isUnread: notice.isUnread && !readIds.contains(notice.id),
      );
    }).toList();
    return unreadOnly
        ? notices.where((notice) => notice.isUnread).toList()
        : notices;
  }

  @override
  Future<Set<String>> getReadIds() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_readKey) ?? const <String>[]).toSet();
  }

  @override
  Future<void> markAsRead(String id) async {
    final previousReadIds = await getReadIds();
    final updatedReadIds = Set<String>.of(previousReadIds)..add(id);
    await _saveReadIds(updatedReadIds);
    try {
      await api.markAsRead(id);
    } catch (_) {
      await _saveReadIds(previousReadIds);
      rethrow;
    }
  }

  @override
  Future<void> markAllAsRead(List<String> ids) async {
    final previousReadIds = await getReadIds();
    final updatedReadIds = Set<String>.of(previousReadIds)..addAll(ids);
    await _saveReadIds(updatedReadIds);
    try {
      await api.markAllAsRead();
    } catch (_) {
      await _saveReadIds(previousReadIds);
      rethrow;
    }
  }

  Future<void> _saveReadIds(Set<String> readIds) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setStringList(_readKey, readIds.toList()..sort())) {
      throw StateError('Could not save read state');
    }
  }
}
