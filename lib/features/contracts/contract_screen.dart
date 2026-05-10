import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

class ContractScreen extends ConsumerWidget {
  const ContractScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final contracts = user == null
        ? <Contract>[]
        : ref.watch(contractRepositoryProvider).forOwner(user.id);

    return Scaffold(
      appBar: AppBar(title: const Text('契約情報')),
      body: contracts.isEmpty
          ? const EmptyState(icon: Icons.description_outlined, title: '契約情報がありません')
          : ListView.separated(
              padding: const EdgeInsets.all(AppPaddings.md),
              itemCount: contracts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _ContractCard(contract: contracts[i]),
            ),
    );
  }
}

class _ContractCard extends ConsumerWidget {
  final Contract contract;
  const _ContractCard({required this.contract});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final property = ref.watch(propertyRepositoryProvider).byId(contract.propertyId);
    final daysLeft = contract.endDate.difference(DateTime.now()).inDays;

    return AppCard(
      onTap: () {
        if (property != null) {
          context.push('/properties/${property.id}');
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.description_outlined, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property?.name ?? '物件',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      contract.managementCompany,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              _StatusChip(status: contract.status),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _Row(label: '契約期間', value: '${Formatters.date(contract.startDate)} 〜 ${Formatters.date(contract.endDate)}'),
                const SizedBox(height: 8),
                _Row(label: '残り日数', value: daysLeft > 0 ? '$daysLeft日' : '満了済み', highlight: contract.status == ContractStatus.expiring),
                const SizedBox(height: 8),
                _Row(label: '月額管理料', value: Formatters.yen(contract.monthlyFee)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('含まれるサービス', style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in contract.services)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    s,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _Row({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: highlight ? scheme.error : null,
              ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final ContractStatus status;
  const _StatusChip({required this.status});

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
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}
