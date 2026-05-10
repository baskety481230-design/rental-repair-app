import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

class PropertyDetailScreen extends ConsumerWidget {
  final String id;
  const PropertyDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final property = ref.watch(propertyRepositoryProvider).byId(id);
    if (property == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.error_outline, title: '物件が見つかりません'),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final contract = ref.watch(contractRepositoryProvider).forProperty(property.id);
    final repairs = (ref.watch(repairsProvider).value ?? const [])
        .where((r) => r.propertyId == property.id)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final inspections = ref.watch(inspectionRepositoryProvider).forProperty(property.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(56, 0, 16, 16),
              title: Text(
                property.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.tertiary.withValues(alpha: 0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      bottom: -20,
                      child: Icon(Icons.apartment, size: 240, color: Colors.white.withValues(alpha: 0.16)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppPaddings.md),
            sliver: SliverList.list(
              children: [
                AppCard(
                  child: Column(
                    children: [
                      _Row(icon: Icons.location_on_outlined, label: '所在地', value: property.address),
                      const Divider(height: 20),
                      _Row(icon: Icons.home_work_outlined, label: '種別', value: property.type),
                      const Divider(height: 20),
                      _Row(icon: Icons.meeting_room_outlined, label: '戸数', value: '${property.units}戸'),
                      const Divider(height: 20),
                      _Row(icon: Icons.calendar_month_outlined, label: '築年', value: '${property.yearBuilt}年'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (contract != null) ...[
                  Text('契約情報', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  AppCard(
                    onTap: () => context.push('/contracts'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                contract.managementCompany,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            _ContractStatusChip(status: contract.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${Formatters.date(contract.startDate)} 〜 ${Formatters.date(contract.endDate)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '月額管理料 ${Formatters.yen(contract.monthlyFee)}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text('修理履歴 (${repairs.length})', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (repairs.isEmpty)
                  AppCard(child: const EmptyState(icon: Icons.handyman_outlined, title: '依頼履歴はありません'))
                else
                  ...repairs.take(5).map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          onTap: () => context.push('/repairs/${r.id}'),
                          child: Row(
                            children: [
                              Icon(r.category.icon, size: 18, color: scheme.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                    Text(Formatters.date(r.createdAt),
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              StatusBadge(status: r.status, dense: true),
                            ],
                          ),
                        ),
                      )),
                const SizedBox(height: 16),
                Text('点検履歴 (${inspections.length})', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (inspections.isEmpty)
                  AppCard(child: const EmptyState(icon: Icons.fact_check_outlined, title: '点検履歴はありません'))
                else
                  ...inspections.map((insp) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          onTap: () => context.push('/inspections'),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _InspectionResultIcon(result: insp.result),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(insp.summary,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${Formatters.date(insp.inspectedAt)} ・ ${insp.inspector}',
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/repairs/new'),
        icon: const Icon(Icons.add),
        label: const Text('修理依頼'),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Row({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _ContractStatusChip extends StatelessWidget {
  final ContractStatus status;
  const _ContractStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      ContractStatus.active => (const Color(0xFF10B981), '有効'),
      ContractStatus.expiring => (const Color(0xFFE08E45), '更新間近'),
      ContractStatus.terminated => (Colors.grey, '終了'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _InspectionResultIcon extends StatelessWidget {
  final InspectionResult result;
  const _InspectionResultIcon({required this.result});

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (result) {
      InspectionResult.good => (const Color(0xFF10B981), Icons.check_circle_outline),
      InspectionResult.attention => (const Color(0xFFE08E45), Icons.warning_amber_outlined),
      InspectionResult.action => (const Color(0xFFDC2626), Icons.priority_high_rounded),
    };
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color),
    );
  }
}
