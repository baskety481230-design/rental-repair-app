import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider).value ?? const [];
    final unread = notifications.where((n) => !n.read).toList();
    final read = notifications.where((n) => n.read).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('通知'),
        actions: [
          if (unread.isNotEmpty)
            TextButton(
              onPressed: () async {
                await ref.read(notificationRepositoryProvider).markAllRead();
              },
              child: const Text('すべて既読'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: '通知はありません',
              subtitle: '新しい通知が届くとここに表示されます',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(AppPaddings.md, AppPaddings.sm, AppPaddings.md, AppPaddings.xl),
              children: [
                if (unread.isNotEmpty) ...[
                  const SectionHeader(title: '未読'),
                  const SizedBox(height: 8),
                  ...unread.map((n) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _NotificationItem(notification: n),
                      )),
                  const SizedBox(height: 16),
                ],
                if (read.isNotEmpty) ...[
                  const SectionHeader(title: '既読'),
                  const SizedBox(height: 8),
                  ...read.map((n) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _NotificationItem(notification: n),
                      )),
                ],
              ],
            ),
    );
  }
}

class _NotificationItem extends ConsumerWidget {
  final AppNotification notification;
  const _NotificationItem({required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: () async {
        if (!notification.read) {
          await ref.read(notificationRepositoryProvider).markRead(notification.id);
        }
        if (notification.linkPath != null && context.mounted) {
          context.push(notification.linkPath!);
        }
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: notification.read
                  ? scheme.surfaceContainerHigh
                  : scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              notification.type.icon,
              size: 22,
              color: notification.read ? scheme.onSurfaceVariant : scheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: notification.read ? FontWeight.w500 : FontWeight.w800,
                            ),
                      ),
                    ),
                    if (!notification.read)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.body,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.relative(notification.createdAt),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
