import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/constants.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

class AdminOwnersScreen extends ConsumerWidget {
  const AdminOwnersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owners = [MockData.owner, ...MockData.otherOwners];
    final scheme = Theme.of(context).colorScheme;
    final repairs = ref.watch(repairsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('オーナー一覧')),
      body: Padding(
        padding: const EdgeInsets.all(AppPaddings.lg),
        child: AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: _Header('オーナー')),
                    Expanded(flex: 3, child: _Header('連絡先')),
                    Expanded(flex: 2, child: _Header('物件数')),
                    Expanded(flex: 2, child: _Header('対応中')),
                    Expanded(flex: 2, child: _Header('最終更新')),
                  ],
                ),
              ),
              ...owners.map((owner) {
                final ownerRepairs = repairs.where((r) => r.ownerId == owner.id).toList();
                final activeCount = ownerRepairs.where((r) => r.status.isActive).length;
                final ownerProperties = ref.watch(propertyRepositoryProvider).forOwner(owner.id);
                final lastUpdate = ownerRepairs.isEmpty
                    ? null
                    : ownerRepairs.map((r) => r.updatedAt).reduce((a, b) => a.isAfter(b) ? a : b);

                return InkWell(
                  onTap: () => _showOwnerDetail(context, owner, ownerProperties, ownerRepairs),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Row(
                            children: [
                              GlassAvatar(name: owner.name, size: 36),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      owner.name,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      owner.email,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            owner.phone ?? '-',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${ownerProperties.length}件',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: activeCount > 0
                                  ? scheme.primary.withValues(alpha: 0.12)
                                  : scheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            constraints: const BoxConstraints(maxWidth: 60),
                            alignment: Alignment.center,
                            child: Text(
                              '$activeCount件',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: activeCount > 0 ? scheme.primary : scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            lastUpdate == null ? '-' : _relative(lastUpdate),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  String _relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inHours < 24) return '${diff.inHours}時間前';
    return '${diff.inDays}日前';
  }

  void _showOwnerDetail(BuildContext context, AppUser owner, List<Property> properties, List<RepairRequest> repairs) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Container(
          width: 520,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GlassAvatar(name: owner.name, size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          owner.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(owner.email, style: Theme.of(context).textTheme.bodySmall),
                        if (owner.phone != null) Text(owner.phone!, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('物件 (${properties.length})', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...properties.map((p) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.apartment, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        Text(p.address, style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  )),
              const SizedBox(height: 16),
              Text('依頼 (${repairs.length})', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...repairs.take(5).map((r) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(r.category.icon, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        StatusBadge(status: r.status, dense: true),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
