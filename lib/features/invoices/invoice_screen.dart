import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

class InvoiceScreen extends ConsumerWidget {
  const InvoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final invoices = user == null
        ? <Invoice>[]
        : ref.watch(invoiceRepositoryProvider).forOwner(user.id);

    final unpaid = invoices.where((i) => i.status != InvoiceStatus.paid).toList();
    final paid = invoices.where((i) => i.status == InvoiceStatus.paid).toList();

    final totalUnpaid = unpaid.fold<int>(0, (a, b) => a + b.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('請求書')),
      body: invoices.isEmpty
          ? const EmptyState(icon: Icons.receipt_long_outlined, title: '請求はありません')
          : ListView(
              padding: const EdgeInsets.all(AppPaddings.md),
              children: [
                _Summary(unpaid: totalUnpaid, count: unpaid.length),
                const SizedBox(height: 24),
                if (unpaid.isNotEmpty) ...[
                  const SectionHeader(title: '未払い'),
                  const SizedBox(height: 8),
                  ...unpaid.map((i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _InvoiceCard(invoice: i),
                      )),
                  const SizedBox(height: 16),
                ],
                if (paid.isNotEmpty) ...[
                  const SectionHeader(title: '支払い済み'),
                  const SizedBox(height: 8),
                  ...paid.map((i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _InvoiceCard(invoice: i),
                      )),
                ],
              ],
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  final int unpaid;
  final int count;
  const _Summary({required this.unpaid, required this.count});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: count > 0 ? [scheme.error, const Color(0xFFB91C1C)] : [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count > 0 ? '未払いの請求' : '未払いはありません',
            style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.yen(unpaid),
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
          ),
          if (count > 0) ...[
            const SizedBox(height: 4),
            Text(
              '$count件の請求書が未払いです',
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvoiceCard extends ConsumerWidget {
  final Invoice invoice;
  const _InvoiceCard({required this.invoice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final property = ref.watch(propertyRepositoryProvider).byId(invoice.propertyId);
    final overdue = invoice.status != InvoiceStatus.paid && invoice.dueAt.isBefore(DateTime.now());

    return AppCard(
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (_) => _InvoiceDetailSheet(invoice: invoice),
        );
      },
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: invoice.status == InvoiceStatus.paid
                  ? const Color(0xFF10B981).withValues(alpha: 0.15)
                  : scheme.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              invoice.status == InvoiceStatus.paid ? Icons.check_circle_outline : Icons.receipt_long_outlined,
              color: invoice.status == InvoiceStatus.paid ? const Color(0xFF10B981) : scheme.error,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoice.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  property?.name ?? '',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      '期限 ${Formatters.date(invoice.dueAt)}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: overdue ? scheme.error : scheme.onSurfaceVariant,
                            fontWeight: overdue ? FontWeight.w700 : FontWeight.w400,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            Formatters.yen(invoice.amount),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _InvoiceDetailSheet extends ConsumerWidget {
  final Invoice invoice;
  const _InvoiceDetailSheet({required this.invoice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final property = ref.watch(propertyRepositoryProvider).byId(invoice.propertyId);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppPaddings.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Text(invoice.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _DetailRow(label: '物件', value: property?.name ?? '-'),
            _DetailRow(label: '発行日', value: Formatters.date(invoice.issuedAt)),
            _DetailRow(label: '支払期限', value: Formatters.date(invoice.dueAt)),
            const Divider(height: 24),
            Row(
              children: [
                Text('合計', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(
                  Formatters.yen(invoice.amount),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (invoice.status != InvoiceStatus.paid)
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('支払いページへ遷移します（デモ）')),
                  );
                },
                icon: const Icon(Icons.payment),
                label: const Text('支払う'),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Color(0xFF10B981)),
                    SizedBox(width: 8),
                    Text('支払い済み', style: TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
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
      ),
    );
  }
}
