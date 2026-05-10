import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';
import '../shell/owner_shell.dart';

class PropertyListScreen extends ConsumerWidget {
  const PropertyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final properties = user == null
        ? <Property>[]
        : ref.watch(propertyRepositoryProvider).forOwner(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('物件'),
        actions: const [NotificationBell(), SizedBox(width: 8)],
      ),
      body: properties.isEmpty
          ? const EmptyState(
              icon: Icons.apartment,
              title: '管理物件がありません',
              subtitle: '管理会社にお問い合わせください',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppPaddings.md, AppPaddings.sm, AppPaddings.md, AppPaddings.xl),
              itemCount: properties.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _PropertyCard(property: properties[i]),
            ),
    );
  }
}

class _PropertyCard extends ConsumerWidget {
  final Property property;
  const _PropertyCard({required this.property});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final repairs = ref
        .watch(repairsProvider)
        .value
        ?.where((r) => r.propertyId == property.id)
        .toList() ??
        const [];
    final activeRepairs = repairs.where((r) => r.status.isActive).length;

    return AppCard(
      onTap: () => context.push('/properties/${property.id}'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 8,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [scheme.primary.withValues(alpha: 0.6), scheme.tertiary.withValues(alpha: 0.5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -20,
                    bottom: -10,
                    child: Icon(
                      Icons.apartment,
                      size: 160,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            property.type,
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppPaddings.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  property.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        property.address,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _PropertyStat(
                      icon: Icons.meeting_room_outlined,
                      label: '${property.units}戸',
                    ),
                    const SizedBox(width: 16),
                    _PropertyStat(
                      icon: Icons.calendar_month_outlined,
                      label: '${property.yearBuilt}年築',
                    ),
                    const SizedBox(width: 16),
                    _PropertyStat(
                      icon: Icons.build_outlined,
                      label: '対応中 $activeRepairs件',
                      highlight: activeRepairs > 0,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;
  const _PropertyStat({required this.icon, required this.label, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = highlight ? scheme.primary : scheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
