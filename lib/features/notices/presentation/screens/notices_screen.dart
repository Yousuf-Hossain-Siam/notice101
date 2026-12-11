import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/notice.dart';
import '../providers/notice_providers.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticeControllerProvider);
    final filter = ref.watch(noticeFilterProvider);
    final expandedId = ref.watch(expandedNoticeProvider);
    final isDark = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'app_title'.tr(),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Light theme' : 'Dark theme',
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          PopupMenuButton<Locale>(
            tooltip: 'Language',
            onSelected: (locale) => context.setLocale(locale),
            itemBuilder: (_) => const [
              PopupMenuItem(value: Locale('en', 'US'), child: Text('English')),
              PopupMenuItem(value: Locale('bn', 'BD'), child: Text('বাংলা')),
            ],
            icon: const Icon(Icons.language),
          ),
        ],
      ),
      body: noticesAsync.when(
        loading: () => const _SkeletonList(),
        error: (_, _) => _ErrorState(
          onRetry: () => ref.read(noticeControllerProvider.notifier).refresh(),
        ),
        data: (notices) {
          final unreadCount = notices.where((notice) => notice.isUnread).length;
          final filtered = notices.where((notice) {
            if (filter == 'Unread') return notice.isUnread;
            if (filter == 'Exams') return notice.category == 'Exams';
            if (filter == 'Classes') return notice.category == 'Classes';
            if (filter == 'General') return notice.category == 'General';
            return true;
          }).toList();

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(noticeControllerProvider.notifier).refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    const SizedBox(width: 4),
                    if (unreadCount > 0)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: unreadCount == 0
                          ? null
                          : () async {
                              final success = await ref
                                  .read(noticeControllerProvider.notifier)
                                  .markAllAsRead();
                              if (!success && context.mounted) {
                                _showSaveError(context, () {
                                  ref
                                      .read(noticeControllerProvider.notifier)
                                      .markAllAsRead();
                                });
                              }
                            },
                      child: Text(
                        'mark_all_read'.tr(),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Unread', 'Exams', 'Classes', 'General']
                        .map((value) {
                          final label = {
                            'All': 'all',
                            'Unread': 'unread',
                            'Exams': 'exams',
                            'Classes': 'classes',
                            'General': 'general',
                          }[value]!.tr();
                          final selected = filter == value;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: selected,
                              onSelected: (_) => ref
                                  .read(noticeFilterProvider.notifier)
                                  .setFilter(value),
                              selectedColor: AppColors.primary,
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.surface,
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppColors.muted,
                                fontWeight: FontWeight.w700,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : const Color(0xFFCDD4DE),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  SizedBox(
                    height: 420,
                    child: filter == 'Unread'
                        ? const _CaughtUpState()
                        : const _EmptyState(),
                  )
                else
                  ...filtered.map(
                    (notice) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NoticeCard(
                        notice: notice,
                        expanded: expandedId == notice.id,
                        onTap: () async {
                          ref
                              .read(expandedNoticeProvider.notifier)
                              .toggle(notice.id);
                          if (notice.isUnread) {
                            final success = await ref
                                .read(noticeControllerProvider.notifier)
                                .markAsRead(notice.id);
                            if (!success && context.mounted) {
                              _showSaveError(context, () {
                                ref
                                    .read(noticeControllerProvider.notifier)
                                    .markAsRead(notice.id);
                              });
                            }
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSaveError(BuildContext context, VoidCallback retry) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF263044),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        content: Text('save_failed'.tr()),
        action: SnackBarAction(
          label: 'retry'.tr().toUpperCase(),
          textColor: const Color(0xFFFFD54F),
          onPressed: retry,
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;
  const _NoticeCard({
    required this.notice,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? AppColors.darkSurface : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD8DDE5)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  notice.icon == 'video'
                      ? Icons.videocam_rounded
                      : notice.icon == 'exam'
                      ? Icons.description_rounded
                      : Icons.notifications_none_rounded,
                  color: AppColors.navy,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notice.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    if (expanded) ...[
                      const SizedBox(height: 8),
                      Text(
                        notice.body,
                        style: TextStyle(
                          color: dark ? Colors.white70 : AppColors.ink,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Text(
                      '${notice.timeLabel} · ${{'Exams': 'exams', 'Classes': 'classes', 'General': 'general'}[notice.category]!.tr()}',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (notice.isUnread)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 6),
                  child: Text(
                    'new'.tr(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();
  @override
  Widget build(BuildContext context) => ListView.builder(
    key: const ValueKey('notice-skeleton'),
    padding: const EdgeInsets.all(16),
    itemCount: 5,
    itemBuilder: (_, _) => Container(
      height: 82,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EBEF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFDDE2E8),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 10,
                  width: 220,
                  color: const Color(0xFFDDE2E8),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 8,
                  width: 130,
                  color: const Color(0xFFDDE2E8),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 86,
          height: 86,
          decoration: const BoxDecoration(
            color: Color(0xFFE5F4F8),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.campaign_outlined,
            size: 38,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'no_notices'.tr(),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          'no_notices_hint'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted),
        ),
      ],
    ),
  );
}

class _CaughtUpState extends StatelessWidget {
  const _CaughtUpState();
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 86,
          height: 86,
          decoration: const BoxDecoration(
            color: Color(0xFFE5F4F8),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_outline_rounded,
            size: 38,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'caught_up'.tr(),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          'caught_up_hint'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted),
        ),
      ],
    ),
  );
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 86,
          height: 86,
          decoration: const BoxDecoration(
            color: Color(0xFFF4E8EB),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.warning_amber_rounded,
            size: 38,
            color: Color(0xFF8A7CA8),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'load_error'.tr(),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          'load_error_hint'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: onRetry,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Text('retry'.tr()),
        ),
      ],
    ),
  );
}
