import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/constants.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/app_widgets.dart';

const _uuid = Uuid();

class NewRepairScreen extends ConsumerStatefulWidget {
  const NewRepairScreen({super.key});

  @override
  ConsumerState<NewRepairScreen> createState() => _NewRepairScreenState();
}

class _NewRepairScreenState extends ConsumerState<NewRepairScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String? _propertyId;
  RepairCategory _category = RepairCategory.water;
  RepairUrgency _urgency = RepairUrgency.medium;
  final List<RepairAttachment> _attachments = [];
  bool _submitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.media,
        withData: false,
      );
      if (result == null) return;
      setState(() {
        for (final f in result.files) {
          _attachments.add(RepairAttachment(
            id: _uuid.v4(),
            name: f.name,
            type: _typeFromExt(f.extension ?? ''),
            sizeBytes: f.size,
          ));
        }
      });
    } catch (_) {
      _addDemoAttachment();
    }
  }

  void _addDemoAttachment() {
    setState(() {
      _attachments.add(RepairAttachment(
        id: _uuid.v4(),
        name: 'demo_${_attachments.length + 1}.jpg',
        type: 'image/jpeg',
        sizeBytes: 1024 * 1024 * 2,
      ));
    });
  }

  String _typeFromExt(String ext) {
    final e = ext.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(e)) return 'image/$e';
    if (['mp4', 'mov', 'webm'].contains(e)) return 'video/$e';
    return 'application/$e';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_propertyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('物件を選択してください')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) return;
      final created = await ref.read(repairRepositoryProvider).create(
            ownerId: user.id,
            propertyId: _propertyId!,
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            category: _category,
            urgency: _urgency,
            attachments: List.unmodifiable(_attachments),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('修理依頼を送信しました')),
      );
      context.pushReplacement('/repairs/${created.id}');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider);
    final properties = user == null
        ? <Property>[]
        : ref.watch(propertyRepositoryProvider).forOwner(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('新規修理依頼'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppPaddings.md),
          children: [
            _Label(text: '対象物件', required: true),
            const SizedBox(height: 8),
            _PropertyDropdown(
              properties: properties,
              value: _propertyId,
              onChanged: (v) => setState(() => _propertyId = v),
            ),
            const SizedBox(height: 20),
            _Label(text: 'カテゴリ', required: true),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in RepairCategory.values)
                  _CategoryTile(
                    category: c,
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _Label(text: '緊急度', required: true),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final u in RepairUrgency.values)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: u == RepairUrgency.values.last ? 0 : 8),
                      child: _UrgencyTile(
                        urgency: u,
                        selected: _urgency == u,
                        onTap: () => setState(() => _urgency = u),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _Label(text: 'タイトル', required: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                hintText: '例: キッチンの蛇口から水漏れ',
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'タイトルを入力してください' : null,
            ),
            const SizedBox(height: 20),
            _Label(text: '詳細説明', required: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: '症状、発生時期、状況などを詳しく記入',
              ),
              validator: (v) => v == null || v.trim().isEmpty ? '詳細を入力してください' : null,
            ),
            const SizedBox(height: 20),
            _Label(text: '写真・動画 (任意)'),
            const SizedBox(height: 8),
            _AttachmentSection(
              attachments: _attachments,
              onPick: _pickFiles,
              onAddDemo: _addDemoAttachment,
              onRemove: (a) => setState(() => _attachments.remove(a)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.shield_outlined, color: scheme.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '送信内容は管理会社の担当者のみが閲覧します',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppPaddings.md),
          child: FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: _submitting
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                : const Icon(Icons.send),
            label: Text(_submitting ? '送信中...' : '依頼を送信'),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final bool required;
  const _Label({required this.text, this.required = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(text, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
        if (required) ...[
          const SizedBox(width: 4),
          const Text('*', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800)),
        ],
      ],
    );
  }
}

class _PropertyDropdown extends StatelessWidget {
  final List<Property> properties;
  final String? value;
  final ValueChanged<String?> onChanged;

  const _PropertyDropdown({required this.properties, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.apartment),
      ),
      hint: const Text('物件を選択'),
      items: [
        for (final p in properties)
          DropdownMenuItem(
            value: p.id,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  p.address,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final RepairCategory category;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryTile({required this.category, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.shortAnimDuration,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: 18,
              color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              category.label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UrgencyTile extends StatelessWidget {
  final RepairUrgency urgency;
  final bool selected;
  final VoidCallback onTap;
  const _UrgencyTile({required this.urgency, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.shortAnimDuration,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? urgency.color.withValues(alpha: 0.18) : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? urgency.color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            urgency.label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? urgency.color : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
    );
  }
}

class _AttachmentSection extends StatelessWidget {
  final List<RepairAttachment> attachments;
  final VoidCallback onPick;
  final VoidCallback onAddDemo;
  final void Function(RepairAttachment) onRemove;

  const _AttachmentSection({
    required this.attachments,
    required this.onPick,
    required this.onAddDemo,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onPick,
                icon: const Icon(Icons.attach_file),
                label: const Text('ファイルを選択'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onAddDemo,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('デモ画像追加'),
              ),
            ),
          ],
        ),
        if (attachments.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: attachments.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => AttachmentPreview(
                attachment: attachments[i],
                onRemove: () => onRemove(attachments[i]),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '合計 ${attachments.length}件 / ${Formatters.fileSize(attachments.fold<int>(0, (a, b) => a + b.sizeBytes))}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
