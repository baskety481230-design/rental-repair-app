import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

enum _SortBy { newest, oldest, urgency }

class AdminRepairsScreen extends ConsumerStatefulWidget {
  const AdminRepairsScreen({super.key});

  @override
  ConsumerState<AdminRepairsScreen> createState() => _AdminRepairsScreenState();
}

class _AdminRepairsScreenState extends ConsumerState<AdminRepairsScreen> {
  RepairStatus? _statusFilter;
  RepairUrgency? _urgencyFilter;
  _SortBy _sort = _SortBy.newest;
  String _query = '';
  RepairRequest? _selected;

  List<RepairRequest> _filtered(List<RepairRequest> all) {
    var list = all.where((r) {
      if (_statusFilter != null && r.status != _statusFilter) return false;
      if (_urgencyFilter != null && r.urgency != _urgencyFilter) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!r.title.toLowerCase().contains(q) &&
            !r.description.toLowerCase().contains(q)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _SortBy.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _SortBy.oldest:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case _SortBy.urgency:
        list.sort((a, b) => b.urgency.index.compareTo(a.urgency.index));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(repairsProvider).value ?? const [];
    final list = _filtered(all);

    return Scaffold(
      appBar: AppBar(title: const Text('修理依頼一覧')),
      body: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppPaddings.lg),
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextField(
                          decoration: const InputDecoration(
                            hintText: 'タイトル・説明で検索',
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<RepairStatus?>(
                                initialValue: _statusFilter,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.filter_list),
                                  hintText: 'ステータス',
                                ),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('すべてのステータス')),
                                  for (final s in RepairStatus.values)
                                    DropdownMenuItem(value: s, child: Text(s.label)),
                                ],
                                onChanged: (v) => setState(() => _statusFilter = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<RepairUrgency?>(
                                initialValue: _urgencyFilter,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.priority_high),
                                  hintText: '緊急度',
                                ),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('すべての緊急度')),
                                  for (final u in RepairUrgency.values)
                                    DropdownMenuItem(value: u, child: Text(u.label)),
                                ],
                                onChanged: (v) => setState(() => _urgencyFilter = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<_SortBy>(
                                initialValue: _sort,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.sort),
                                  hintText: '並び順',
                                ),
                                items: const [
                                  DropdownMenuItem(value: _SortBy.newest, child: Text('新しい順')),
                                  DropdownMenuItem(value: _SortBy.oldest, child: Text('古い順')),
                                  DropdownMenuItem(value: _SortBy.urgency, child: Text('緊急度順')),
                                ],
                                onChanged: (v) => setState(() => _sort = v ?? _SortBy.newest),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? const EmptyState(icon: Icons.search_off, title: '該当する依頼がありません')
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: AppPaddings.lg),
                          itemCount: list.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) => _AdminRepairRow(
                            repair: list[i],
                            selected: _selected?.id == list[i].id,
                            onTap: () => setState(() => _selected = list[i]),
                          ),
                        ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
          Expanded(
            flex: 4,
            child: _selected != null
                ? _DetailPane(repair: _selected!)
                : const EmptyState(
                    icon: Icons.touch_app_outlined,
                    title: '左側から依頼を選択',
                    subtitle: '詳細とアクションがここに表示されます',
                  ),
          ),
        ],
      ),
    );
  }
}

class _AdminRepairRow extends ConsumerWidget {
  final RepairRequest repair;
  final bool selected;
  final VoidCallback onTap;

  const _AdminRepairRow({
    required this.repair,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final property = ref.watch(propertyRepositoryProvider).byId(repair.propertyId);
    return AppCard(
      onTap: onTap,
      color: selected ? scheme.primaryContainer.withValues(alpha: 0.4) : null,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(repair.category.icon, color: scheme.primary, size: 20),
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  UrgencyBadge(urgency: repair.urgency),
                  const SizedBox(width: 6),
                  StatusBadge(status: repair.status, dense: true),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                Formatters.relative(repair.createdAt),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailPane extends ConsumerWidget {
  final RepairRequest repair;
  const _DetailPane({required this.repair});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final property = ref.watch(propertyRepositoryProvider).byId(repair.propertyId);
    final owner = repair.ownerId == MockData.owner.id ? MockData.owner : null;

    return Container(
      color: scheme.surface,
      child: ListView(
        padding: const EdgeInsets.all(AppPaddings.lg),
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(repair.category.icon, color: scheme.primary, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusBadge(status: repair.status),
                        const SizedBox(width: 8),
                        UrgencyBadge(urgency: repair.urgency),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      repair.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('オーナー', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          GlassAvatar(name: owner?.name ?? '?', size: 28),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              owner?.name ?? '-',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('物件', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(
                        property?.name ?? '-',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('依頼内容', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  repair.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
                if (repair.attachments.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: repair.attachments.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => AttachmentPreview(attachment: repair.attachments[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ステータス更新', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in RepairStatus.values)
                      ChoiceChip(
                        label: Text(s.label),
                        selected: repair.status == s,
                        onSelected: (v) async {
                          if (!v) return;
                          await ref.read(repairRepositoryProvider).updateStatus(repair.id, s);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('ステータスを「${s.label}」に更新しました')),
                            );
                          }
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('業者を割り当て（デモ）')),
                    );
                  },
                  icon: const Icon(Icons.engineering_outlined),
                  label: const Text('業者を割り当て'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('オーナーへ通知を送信しました')),
                    );
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('オーナーへ通知'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
