import 'package:flutter/material.dart';

class ProviderCard extends StatelessWidget {
  final Map<String, dynamic> provider;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onFetchModels;
  final Function(String modelId) onTestModel;
  final Function(String modelId) onDeleteModel;

  const ProviderCard({
    super.key,
    required this.provider,
    required this.onEdit,
    required this.onDelete,
    required this.onFetchModels,
    required this.onTestModel,
    required this.onDeleteModel,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final id = provider['id'] ?? '';
    final name = provider['name'] ?? id;
    final baseUrl = provider['baseUrl'] ?? '';
    final models = (provider['models'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题行
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.cloud, color: colorScheme.onPrimaryContainer, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      Text(baseUrl, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant, fontFamily: 'monospace')),
                    ],
                  ),
                ),
                // 获取模型按钮
                FilledButton.icon(
                  onPressed: onFetchModels,
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('获取模型'),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('编辑')])),
                    PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), const SizedBox(width: 8), const Text('删除', style: TextStyle(color: Colors.red))])),
                  ],
                  onSelected: (v) { if (v == 'edit') onEdit(); else onDelete(); },
                ),
              ],
            ),

            // 模型列表
            if (models.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Text('已添加模型 (${models.length})', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...models.map((m) => _buildModelRow(context, m, colorScheme)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModelRow(BuildContext context, Map<String, dynamic> model, ColorScheme colorScheme) {
    final modelId = model['id'] ?? '';
    final hasReasoning = model['reasoning'] == true;
    final input = (model['input'] as List?)?.join(', ') ?? 'text';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.psychology, size: 16, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(modelId, style: const TextStyle(fontWeight: FontWeight.w500, fontFamily: 'monospace')),
                Row(
                  children: [
                    if (hasReasoning) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: colorScheme.primaryContainer, borderRadius: BorderRadius.circular(4)),
                        child: Text('reasoning', style: TextStyle(fontSize: 10, color: colorScheme.onPrimaryContainer)),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text('input: $input', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
          // 测试按钮
          IconButton(
            icon: const Icon(Icons.play_arrow, size: 18),
            tooltip: '测试',
            onPressed: () => onTestModel(modelId),
            color: colorScheme.primary,
          ),
          // 删除按钮
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18),
            tooltip: '删除',
            onPressed: () => onDeleteModel(modelId),
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}
