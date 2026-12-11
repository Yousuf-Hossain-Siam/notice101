import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/mock_notice_api.dart';
import '../models/notice_model.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  final MockNoticeApi api;
  NoticeRepositoryImpl(this.api);

  static const _readKey = 'notice_read_ids';
  bool failNextSave = false;

  void failNextSaveOnce() {
    failNextSave = true;
  }

  void _throwIfNextSaveIsConfiguredToFail() {
    if (!failNextSave) return;
    failNextSave = false;
    throw Exception('Could not save read state');
  }

  @override
  Future<List<Notice>> getNotices() async {
    final readIds = await getReadIds();
    final raw = await api.fetchNotices();
    return raw.map((item) {
      final model = NoticeModel.fromJson(item as Map<String, dynamic>);
      return model.toEntity().copyWith(
        isUnread: !readIds.contains(model.id) && model.isUnread,
      );
    }).toList();
  }

  @override
  Future<Set<String>> getReadIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_readKey) ?? const <String>[]).toSet();
  }

  @override
  Future<void> markAsRead(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    _throwIfNextSaveIsConfiguredToFail();
    final prefs = await SharedPreferences.getInstance();
    final ids = (prefs.getStringList(_readKey) ?? const <String>[]).toSet()
      ..add(id);
    if (!await prefs.setStringList(_readKey, ids.toList())) {
      throw Exception('Could not save read state');
    }
  }

  @override
  Future<void> markAllAsRead(List<String> ids) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    _throwIfNextSaveIsConfiguredToFail();
    final prefs = await SharedPreferences.getInstance();
    final current = (prefs.getStringList(_readKey) ?? const <String>[]).toSet();
    current.addAll(ids);
    if (!await prefs.setStringList(_readKey, current.toList())) {
      throw Exception('Could not save read state');
    }
  }
}
