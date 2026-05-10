import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

class RepairDetailScreen extends ConsumerWidget {
  final String id;
  const RepairDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repair = ref.watch(repairByIdProvider(id));
    final scheme = Theme.of(context).colorScheme;

    if (repair == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: '依頼が見つかりません',
        ),
      );
    }

    final property = ref.watch(propertyRepositoryProvider).byId(repair.propertyId);
    final invoices = ref
        .watch(invoiceRepositoryProvider)
        .forOwner(repair.ownerId)
        .where((i) => i.repairRequestId == repair.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('依頼詳細'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppPaddings.md, AppPaddings.md, AppPaddings.md, AppPaddings.xl),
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
                    const SizedBox(height: 8),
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
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(icon: Icons.apartment, label: '物件', value: property?.name ?? '-'),
                const Divider(height: 20),
                _DetailRow(icon: Icons.category_outlined, label: 'カテゴリ', value: repair.category.label),
                const Divider(height: 20),
                _DetailRow(icon: Icons.calendar_today, label: '依頼日', value: Formatters.dateTime(repair.createdAt)),
                if (repair.scheduledAt != null) ...[
                  const Divider(height: 20),
                  _DetailRow(
                    icon: Icons.event_available,
                    label: '訪問予定',
                    value: Formatters.dateTime(repair.scheduledAt!),
                    highlight: true,
                  ),
                ],
                if (repair.assignedContractor != null) ...[
                  const Divider(height: 20),
                  _DetailRow(icon: Icons.engineering_outlined, label: '担当業者', value: repair.assignedContractor!),
                ],
                if (repair.estimatedCost != null) ...[
                  const Divider(height: 20),
                  _DetailRow(icon: Icons.payments_outlined, label: '見積もり', value: Formatters.yen(repair.estimatedCost!)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('内容', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              repair.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ),
          if (repair.attachments.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('添付ファイル (${repair.attachments.length})', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: repair.attachments.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => AttachmentPreview(attachment: repair.attachments[i]),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text('進行状況', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: _StatusTimeline(repair: repair),
          ),
          if (invoices.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('関連請求', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...invoices.map((inv) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    onTap: () => context.push('/invoices'),
                    child: Row(
                      children: [
                        Icon(Icons.receipt_long_outlined, color: scheme.tertiary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(inv.title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                              Text(
                                '支払期限 ${Formatters.date(inv.dueAt)}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          Formatters.yen(inv.amount),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppPaddings.md),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final threadId = ref
                        .read(chatRepositoryProvider)
                        .threadById('thread-001')
                        ?.id;
                    if (threadId != null) {
                      context.push('/chat/$threadId');
                    } else {
                      context.push('/chat');
                    }
                  },
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('チャットを開く'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: repair.status == RepairStatus.cancelled || repair.status == RepairStatus.completed
                      ? null
                      : () => _showStatusActions(context, ref, repair),
                  icon: const Icon(Icons.tune),
                  label: const Text('ステータス更新'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatusActions(BuildContext context, WidgetRef ref, RepairRequest repair) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text('ステータス更新', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final s in RepairStatus.values.where((s) => s != RepairStatus.cancelled))
              ListTile(
                leading: StatusBadge(status: s, dense: true),
                title: Text(s.label),
                onTap: () async {
                  Navigator.pop(context);
                  await ref.read(repairRepositoryProvider).updateStatus(repair.id, s);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('ステータスを「${s.label}」に更新しました')),
                    );
                  }
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: highlight ? scheme.primary : scheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
                  color: highlight ? scheme.primary : null,
                ),
          ),
        ),
      ],
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final RepairRequest repair;
  const _StatusTimeline({required this.repair});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stages = [
      RepairStatus.received,
      RepairStatus.inProgress,
      RepairStatus.scheduled,
      RepairStatus.completed,
    ];
    final currentIdx = stages.indexOf(repair.status);

    return Column(
      children: List.generate(stages.length, (i) {
        final s = stages[i];
        final reached = i <= currentIdx;
        final current = i == currentIdx;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: reached ? scheme.primary : scheme.surfaceContainerHigh,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: current ? scheme.primary : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: reached
                        ? const Icon(Icons.check, color: Colors.white, size: 14)
                        : null,
                  ),
                  if (i < stages.length - 1)
                    Container(
                      width: 2,
                      height: 24,
                      color: i < currentIdx ? scheme.primary : scheme.surfaceContainerHigh,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  s.label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                        color: reached ? null : scheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
