import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';
import '../controllers/notice_controller.dart';
import '../providers/notice_providers.dart';

enum _DebugAction { failLoad, failSave, emptyResponse }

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
            tooltip: (isDark ? 'light_theme' : 'dark_theme').tr(),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          PopupMenuButton<Locale>(
            tooltip: 'language'.tr(),
            onSelected: (locale) => context.setLocale(locale),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: const Locale('en', 'US'),
                child: Text('english'.tr()),
              ),
              PopupMenuItem(
                value: const Locale('bn', 'BD'),
                child: Text('bangla'.tr()),
              ),
            ],
            icon: const Icon(Icons.language),
          ),
          if (kDebugMode)
            PopupMenuButton<_DebugAction>(
              tooltip: 'debug_controls'.tr(),
              onSelected: (action) async {
                final api = ref.read(mockNoticeApiProvider);
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                if (action == _DebugAction.failLoad) {
                  api.failNextLoadOnce();
                  await ref.read(noticeControllerProvider.notifier).refresh();
                } else if (action == _DebugAction.emptyResponse) {
                  api.returnEmptyNextLoadOnce();
                  await ref.read(noticeControllerProvider.notifier).refresh();
                } else {
                  api.failNextSaveOnce();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('next_save_will_fail'.tr()),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _DebugAction.failLoad,
                  child: Text('fail_next_load'.tr()),
                ),
                PopupMenuItem(
                  value: _DebugAction.failSave,
                  child: Text('fail_next_save'.tr()),
                ),
                PopupMenuItem(
                  value: _DebugAction.emptyResponse,
                  child: Text('show_empty_state'.tr()),
                ),
              ],
              icon: const Icon(Icons.bug_report_outlined),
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
            if (filter == 'unread') return notice.isUnread;
            if (filter == 'all') return true;
            return notice.category == filter;
          }).toList();

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(noticeControllerProvider.notifier).refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.large,
                AppSpacing.small,
                AppSpacing.large,
                AppSpacing.xLarge,
              ),
              children: [
                Row(
                  children: [
                    if (unreadCount > 0)
                      Semantics(
                        label: '$unreadCount ${'unread'.tr()}',
                        child: Container(
                          margin: const EdgeInsets.only(
                            right: AppSpacing.small,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.badgeHorizontal,
                            vertical: AppSpacing.badgeVertical,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softPrimary,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.badgeRadius,
                            ),
                          ),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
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
                const SizedBox(height: AppSpacing.small),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['all', 'unread', 'exams', 'classes', 'general']
                        .map((key) {
                          final selected = filter == key;
                          return Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.small,
                            ),
                            child: ChoiceChip(
                              label: Text(key.tr()),
                              selected: selected,
                              onSelected: (_) => ref
                                  .read(noticeFilterProvider.notifier)
                                  .setFilter(key),
                              selectedColor: AppColors.primary,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surface,
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppColors.muted,
                                fontWeight: FontWeight.w700,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.chipRadius,
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                if (notices.isEmpty)
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * .52,
                    child: const _EmptyState(),
                  )
                else if (filtered.isEmpty)
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * .52,
                    child: filter == 'unread'
                        ? const _CaughtUpState()
                        : const _FilterEmptyState(),
                  )
                else
                  ...filtered.map(
                    (notice) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.cardGap,
                      ),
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
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.small + 2),
        ),
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.medium,
          0,
          AppSpacing.medium,
          AppSpacing.medium,
        ),
        content: Text('save_failed'.tr()),
        action: SnackBarAction(
          label: 'retry'.tr().toUpperCase(),
          textColor: AppColors.warning,
          onPressed: retry,
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.expanded,
    required this.onTap,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final languageCode = context.locale.languageCode;
    final icon = switch (notice.category) {
      'classes' => Icons.menu_book_rounded,
      'exams' => Icons.assignment_outlined,
      _ => Icons.campaign_outlined,
    };

    return AnimatedOpacity(
      key: ValueKey('notice-${notice.id}'),
      opacity: notice.isUnread ? 1 : .72,
      duration: const Duration(milliseconds: 180),
      child: Material(
        color: dark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              border: Border.all(
                color: notice.isUnread ? AppColors.primary : AppColors.border,
                width: notice.isUnread ? 1.4 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: AppSpacing.noticeIconSize,
                  height: AppSpacing.noticeIconSize,
                  decoration: BoxDecoration(
                    color: AppColors.softPrimary,
                    borderRadius: BorderRadius.circular(AppSpacing.medium),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 23),
                ),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice.titleFor(languageCode),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: notice.isUnread
                              ? FontWeight.w800
                              : FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      if (expanded) ...[
                        const SizedBox(height: AppSpacing.small),
                        Text(
                          notice.bodyFor(languageCode),
                          style: TextStyle(
                            color: dark ? Colors.white70 : AppColors.ink,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xSmall + 2),
                      Text(
                        '${notice.publishedAt.substring(0, 5)} · ${notice.category.tr()}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (notice.isUnread)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.small,
                      top: AppSpacing.xSmall,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.fiber_manual_record,
                          color: AppColors.primary,
                          size: 9,
                        ),
                        const SizedBox(width: AppSpacing.xSmall),
                        Text(
                          'new'.tr(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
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
    padding: const EdgeInsets.all(AppSpacing.large),
    itemCount: 6,
    itemBuilder: (context, _) => Container(
      height: AppSpacing.skeletonCardHeight,
      margin: const EdgeInsets.only(bottom: AppSpacing.medium),
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(AppSpacing.medium + 2),
      ),
      child: Row(
        children: [
          Container(
            width: AppSpacing.noticeIconSize,
            height: AppSpacing.noticeIconSize,
            decoration: BoxDecoration(
              color: AppColors.skeletonHighlight,
              borderRadius: BorderRadius.circular(AppSpacing.medium - 2),
            ),
          ),
          const SizedBox(width: AppSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: AppSpacing.small + 2,
                  width: 220,
                  color: AppColors.skeletonHighlight,
                ),
                const SizedBox(height: AppSpacing.medium),
                Container(
                  height: AppSpacing.small,
                  width: 130,
                  color: AppColors.skeletonHighlight,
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
  Widget build(BuildContext context) => _StateMessage(
    icon: Icons.campaign_outlined,
    title: 'no_notices'.tr(),
    message: 'no_notices_hint'.tr(),
  );
}

class _CaughtUpState extends StatelessWidget {
  const _CaughtUpState();

  @override
  Widget build(BuildContext context) => _StateMessage(
    icon: Icons.check_circle_outline_rounded,
    title: 'caught_up'.tr(),
    message: 'caught_up_hint'.tr(),
  );
}

class _FilterEmptyState extends StatelessWidget {
  const _FilterEmptyState();

  @override
  Widget build(BuildContext context) => _StateMessage(
    icon: Icons.filter_alt_off_outlined,
    title: 'no_matching_notices'.tr(),
    message: 'change_filter_hint'.tr(),
  );
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: AppSpacing.stateIconSize,
          height: AppSpacing.stateIconSize,
          decoration: const BoxDecoration(
            color: AppColors.softPrimary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: AppSpacing.stateIconGlyphSize,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.large),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted),
        ),
      ],
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) =>
      _StateMessageWithAction(onRetry: onRetry);
}

class _StateMessageWithAction extends StatelessWidget {
  const _StateMessageWithAction({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.error),
          const SizedBox(height: AppSpacing.large),
          Text(
            'load_error'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            'load_error_hint'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.large),
          FilledButton(onPressed: onRetry, child: Text('retry'.tr())),
        ],
      ),
    ),
  );
}
