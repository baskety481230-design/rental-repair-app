import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repairs = ref.watch(repairsProvider).value ?? const [];
    final scheme = Theme.of(context).colorScheme;

    final activeRepairs = repairs.where((r) => r.status.isActive).toList();
    final completedThisMonth = repairs.where((r) {
      final now = DateTime.now();
      return r.status == RepairStatus.completed &&
          r.updatedAt.isAfter(DateTime(now.year, now.month, 1));
    }).length;
    final urgent = repairs.where((r) => r.urgency == RepairUrgency.high && r.status.isActive).length;

    final byCategory = <RepairCategory, int>{};
    for (final r in repairs) {
      byCategory[r.category] = (byCategory[r.category] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ダッシュボード'),
        actions: [
          IconButton(
            tooltip: '通知',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppPaddings.lg),
        children: [
          Text(
            '管理状況の概要',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            '今日 ${Formatters.date(DateTime.now())}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            childAspectRatio: 1.7,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _StatBig(
                icon: Icons.build_circle_outlined,
                label: '対応中の依頼',
                value: '${activeRepairs.length}',
                trend: '+2',
                trendUp: true,
              ),
              _StatBig(
                icon: Icons.priority_high,
                label: '緊急対応',
                value: '$urgent',
                color: scheme.error,
              ),
              _StatBig(
                icon: Icons.check_circle_outline,
                label: '今月の完了',
                value: '$completedThisMonth',
                color: const Color(0xFF10B981),
              ),
              _StatBig(
                icon: Icons.people_outline,
                label: '管理オーナー',
                value: '4',
                color: scheme.tertiary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '優先度の高い依頼',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => context.go('/admin/repairs'),
                            child: const Text('すべて見る'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...activeRepairs.take(5).map((r) => _AdminRepairRow(repair: r)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'カテゴリ別件数',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 16),
                      ..._sortedCategories(byCategory).map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _CategoryBar(
                              category: e.key,
                              count: e.value,
                              max: byCategory.values.fold<int>(0, (a, b) => a > b ? a : b),
                            ),
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<MapEntry<RepairCategory, int>> _sortedCategories(Map<RepairCategory, int> map) {
    final entries = map.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }
}

class _StatBig extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;
  final String? trend;
  final bool trendUp;

  const _StatBig({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
    this.trend,
    this.trendUp = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.primary;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: c, size: 22),
              ),
              if (trend != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (trendUp ? const Color(0xFF10B981) : scheme.error).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        trendUp ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 11,
                        color: trendUp ? const Color(0xFF10B981) : scheme.error,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        trend!,
                        style: TextStyle(
                          color: trendUp ? const Color(0xFF10B981) : scheme.error,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminRepairRow extends ConsumerWidget {
  final RepairRequest repair;
  const _AdminRepairRow({required this.repair});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final property = ref.watch(propertyRepositoryProvider).byId(repair.propertyId);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => context.go('/admin/repairs'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(
          children: [
            Icon(repair.category.icon, size: 18, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Text(
                repair.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              child: Text(
                property?.name ?? '',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            UrgencyBadge(urgency: repair.urgency),
            const SizedBox(width: 12),
            StatusBadge(status: repair.status, dense: true),
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final RepairCategory category;
  final int count;
  final int max;

  const _CategoryBar({required this.category, required this.count, required this.max});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pct = max > 0 ? count / max : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(category.icon, size: 14, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text(category.label, style: Theme.of(context).textTheme.labelMedium),
            ),
            Text(
              '$count',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: scheme.surfaceContainerHighest,
            color: scheme.primary,
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
