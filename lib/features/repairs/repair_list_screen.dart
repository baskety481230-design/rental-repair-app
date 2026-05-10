import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';
import '../shell/owner_shell.dart';

enum _Filter { all, active, completed }

class RepairListScreen extends ConsumerStatefulWidget {
  const RepairListScreen({super.key});

  @override
  ConsumerState<RepairListScreen> createState() => _RepairListScreenState();
}

class _RepairListScreenState extends ConsumerState<RepairListScreen> {
  _Filter _filter = _Filter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(ownerRepairsProvider);
    final filtered = all.where((r) {
      final matchesFilter = switch (_filter) {
        _Filter.all => true,
        _Filter.active => r.status.isActive,
        _Filter.completed => r.status == RepairStatus.completed,
      };
      final matchesQuery = _query.isEmpty ||
          r.title.toLowerCase().contains(_query.toLowerCase()) ||
          r.description.toLowerCase().contains(_query.toLowerCase());
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('修理依頼'),
        actions: const [NotificationBell(), SizedBox(width: 8)],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppPaddings.md, 0, AppPaddings.md, AppPaddings.sm),
            child: TextField(
              decoration: const InputDecoration(
                hintText: '依頼内容を検索',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppPaddings.md),
              children: [
                _FilterChip(label: 'すべて (${all.length})', selected: _filter == _Filter.all, onTap: () => setState(() => _filter = _Filter.all)),
                const SizedBox(width: 8),
                _FilterChip(label: '対応中 (${all.where((r) => r.status.isActive).length})', selected: _filter == _Filter.active, onTap: () => setState(() => _filter = _Filter.active)),
                const SizedBox(width: 8),
                _FilterChip(label: '完了 (${all.where((r) => r.status == RepairStatus.completed).length})', selected: _filter == _Filter.completed, onTap: () => setState(() => _filter = _Filter.completed)),
              ],
            ),
          ),
          const SizedBox(height: AppPaddings.sm),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.handyman_outlined,
                    title: '該当する依頼がありません',
                    subtitle: '条件を変更するか、新しい依頼を作成してください',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(AppPaddings.md, 0, AppPaddings.md, AppPaddings.xl),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _RepairCard(repair: filtered[i]),
                  ),
          ),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.shortAnimDuration,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

class _RepairCard extends ConsumerWidget {
  final RepairRequest repair;
  const _RepairCard({required this.repair});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final property = ref.watch(propertyRepositoryProvider).byId(repair.propertyId);
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: () => context.push('/repairs/${repair.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    const SizedBox(height: 2),
                    Text(
                      property?.name ?? '',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              StatusBadge(status: repair.status, dense: true),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            repair.description,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              UrgencyBadge(urgency: repair.urgency),
              const SizedBox(width: 8),
              if (repair.attachments.isNotEmpty) ...[
                Icon(Icons.attach_file, size: 14, color: scheme.onSurfaceVariant),
                const SizedBox(width: 2),
                Text(
                  '${repair.attachments.length}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
              const Spacer(),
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
