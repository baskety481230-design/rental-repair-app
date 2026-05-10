import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final theme = ref.watch(themeModeProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('マイページ')),
      body: ListView(
        padding: const EdgeInsets.all(AppPaddings.md),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                GlassAvatar(name: user?.name ?? '?', size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'ゲスト',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      if (user?.phone != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          user!.phone!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'データ'),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.description_outlined,
            label: '契約情報',
            onTap: () => context.push('/contracts'),
          ),
          _SettingsTile(
            icon: Icons.receipt_long_outlined,
            label: '請求書',
            onTap: () => context.push('/invoices'),
          ),
          _SettingsTile(
            icon: Icons.fact_check_outlined,
            label: '点検履歴',
            onTap: () => context.push('/inspections'),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: '表示'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: [
                _ThemeOption(
                  icon: Icons.brightness_auto,
                  label: 'システムに従う',
                  selected: theme == ThemeMode.system,
                  onTap: () => ref.read(themeModeProvider.notifier).set(ThemeMode.system),
                ),
                const Divider(height: 1),
                _ThemeOption(
                  icon: Icons.light_mode_outlined,
                  label: 'ライト',
                  selected: theme == ThemeMode.light,
                  onTap: () => ref.read(themeModeProvider.notifier).set(ThemeMode.light),
                ),
                const Divider(height: 1),
                _ThemeOption(
                  icon: Icons.dark_mode_outlined,
                  label: 'ダーク',
                  selected: theme == ThemeMode.dark,
                  onTap: () => ref.read(themeModeProvider.notifier).set(ThemeMode.dark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: '通知'),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: [
                _SwitchTile(
                  icon: Icons.build_outlined,
                  label: '修理依頼の更新',
                  initial: true,
                ),
                const Divider(height: 1),
                _SwitchTile(
                  icon: Icons.chat_bubble_outline,
                  label: '新着メッセージ',
                  initial: true,
                ),
                const Divider(height: 1),
                _SwitchTile(
                  icon: Icons.event_available_outlined,
                  label: '訪問予定リマインド',
                  initial: true,
                ),
                const Divider(height: 1),
                _SwitchTile(
                  icon: Icons.receipt_long_outlined,
                  label: '請求関連',
                  initial: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'サポート'),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.help_outline,
            label: 'よくある質問',
            onTap: () => _showSnack(context, 'FAQ ページへ遷移（デモ）'),
          ),
          _SettingsTile(
            icon: Icons.policy_outlined,
            label: 'プライバシーポリシー',
            onTap: () => _showSnack(context, 'プライバシーポリシーを表示（デモ）'),
          ),
          _SettingsTile(
            icon: Icons.gavel_outlined,
            label: '利用規約',
            onTap: () => _showSnack(context, '利用規約を表示（デモ）'),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
            },
            icon: const Icon(Icons.logout),
            label: const Text('サインアウト'),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              '${AppConstants.appNameLong} v0.1.0',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showSnack(BuildContext c, String text) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SettingsTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: scheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: selected ? scheme.primary : scheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? scheme.primary : null,
                    ),
              ),
            ),
            if (selected) Icon(Icons.check, color: scheme.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool initial;

  const _SwitchTile({required this.icon, required this.label, required this.initial});

  @override
  State<_SwitchTile> createState() => _SwitchTileState();
}

class _SwitchTileState extends State<_SwitchTile> {
  late bool _on = widget.initial;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(widget.icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          Switch(
            value: _on,
            onChanged: (v) => setState(() => _on = v),
          ),
        ],
      ),
    );
  }
}
