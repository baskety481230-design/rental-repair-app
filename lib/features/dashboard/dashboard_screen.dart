import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';
import '../shell/owner_shell.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final repairs = ref.watch(ownerRepairsProvider);
    final notifications = ref.watch(notificationsProvider).value ?? const [];
    final invoices = ref.watch(invoiceRepositoryProvider).forOwner(user?.id ?? '');
    final properties = ref.watch(propertyRepositoryProvider).forOwner(user?.id ?? '');

    final activeCount = repairs.where((r) => r.status.isActive).length;
    final unpaidCount = invoices.where((i) => i.status != InvoiceStatus.paid).length;
    final unpaidAmount = invoices
        .where((i) => i.status != InvoiceStatus.paid)
        .fold<int>(0, (a, b) => a + b.amount);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'こんにちは、${user?.name ?? "ゲスト"} さん',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 2),
            const Text('ホーム'),
          ],
        ),
        actions: const [
          NotificationBell(),
          SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppPaddings.md, AppPaddings.sm, AppPaddings.md, AppPaddings.xl),
        children: [
          _QuickActionBanner(),
          const SizedBox(height: AppPaddings.md),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.95,
            children: [
              StatTile(
                icon: Icons.build_circle_outlined,
                label: '対応中の依頼',
                value: '$activeCount',
                onTap: () => context.go('/repairs'),
              ),
              StatTile(
                icon: Icons.apartment,
                label: '管理物件',
                value: '${properties.length}',
                color: Theme.of(context).colorScheme.tertiary,
                onTap: () => context.go('/properties'),
              ),
              StatTile(
                icon: Icons.receipt_long_outlined,
                label: '未払い',
                value: '$unpaidCount件',
                color: unpaidCount > 0 ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
                onTap: () => context.push('/invoices'),
              ),
            ],
          ),
          if (unpaidAmount > 0) ...[
            const SizedBox(height: AppPaddings.md),
            _UnpaidBanner(amount: unpaidAmount, count: unpaidCount),
          ],
          const SizedBox(height: AppPaddings.lg),
          SectionHeader(
            title: '最近の修理依頼',
            actionLabel: 'すべて見る',
            onAction: () => context.go('/repairs'),
          ),
          const SizedBox(height: AppPaddings.sm),
          if (repairs.isEmpty)
            AppCard(
              padding: const EdgeInsets.all(24),
              child: const EmptyState(
                icon: Icons.handyman_outlined,
                title: 'まだ依頼がありません',
                subtitle: '右下のボタンから新しい修理依頼を作成できます',
              ),
            )
          else
            ...repairs.take(4).map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RepairListItem(repair: r),
                )),
          const SizedBox(height: AppPaddings.lg),
          SectionHeader(
            title: '通知',
            actionLabel: 'すべて見る',
            onAction: () => context.push('/notifications'),
          ),
          const SizedBox(height: AppPaddings.sm),
          ...notifications.take(3).map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _NotificationTile(notification: n),
              )),
          const SizedBox(height: AppPaddings.xl),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/repairs/new'),
        icon: const Icon(Icons.add),
        label: const Text('新規依頼'),
      ),
    );
  }
}

class _QuickActionBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primary.withValues(alpha: 0.7), scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '修理が必要ですか？',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '写真や動画を添付して、簡単に依頼できます',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Builder(
            builder: (context) => FilledButton.icon(
              onPressed: () => GoRouter.of(context).push('/repairs/new'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: scheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                minimumSize: Size.zero,
              ),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('依頼する'),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnpaidBanner extends StatelessWidget {
  final int amount;
  final int count;
  const _UnpaidBanner({required this.amount, required this.count});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: () => GoRouter.of(context).push('/invoices'),
      color: scheme.errorContainer.withValues(alpha: 0.5),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: scheme.error,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.warning_amber, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count件の未払い請求',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '合計 ${Formatters.yen(amount)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _RepairListItem extends ConsumerWidget {
  final RepairRequest repair;
  const _RepairListItem({required this.repair});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final property = ref.watch(propertyRepositoryProvider).byId(repair.propertyId);
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: () => GoRouter.of(context).push('/repairs/${repair.id}'),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(repair.category.icon, color: scheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repair.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  property?.name ?? '',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(status: repair.status, dense: true),
              const SizedBox(height: 4),
              Text(
                Formatters.relative(repair.updatedAt),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: () {
        if (notification.linkPath != null) GoRouter.of(context).push(notification.linkPath!);
      },
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: notification.read
                  ? scheme.surfaceContainerHigh
                  : scheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              notification.type.icon,
              size: 18,
              color: notification.read ? scheme.onSurfaceVariant : scheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: notification.read ? FontWeight.w500 : FontWeight.w700,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  notification.body,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Formatters.relative(notification.createdAt),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
