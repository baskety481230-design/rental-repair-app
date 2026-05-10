import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';
import '../shell/owner_shell.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threads = ref.watch(chatThreadsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('チャット'),
        actions: const [NotificationBell(), SizedBox(width: 8)],
      ),
      body: threads.isEmpty
          ? const EmptyState(
              icon: Icons.chat_bubble_outline,
              title: 'チャット履歴はありません',
              subtitle: '修理依頼を作成すると、依頼ごとにチャットが開始されます',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppPaddings.md, AppPaddings.sm, AppPaddings.md, AppPaddings.xl),
              itemCount: threads.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _ThreadCard(thread: threads[i]),
            ),
    );
  }
}

class _ThreadCard extends ConsumerWidget {
  final ChatThread thread;
  const _ThreadCard({required this.thread});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: () => context.push('/chat/${thread.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassAvatar(name: '管理 田中', size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        thread.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      Formatters.relative(thread.lastMessageAt),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        thread.lastMessagePreview ?? 'まだメッセージはありません',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: thread.unreadCount > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
                              fontWeight: thread.unreadCount > 0 ? FontWeight.w600 : FontWeight.w400,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (thread.unreadCount > 0)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${thread.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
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
