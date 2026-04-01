import 'package:flutter/material.dart';

class ChannelList extends StatelessWidget {
  final List<Map<String, dynamic>> channels;
  final Function(String, Map<String, dynamic>)? onEdit;
  final Function(String)? onDelete;

  const ChannelList({
    super.key,
    required this.channels,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: channels.length,
      itemBuilder: (context, index) {
        final channel = channels[index];
        final type = channel.keys.first;
        final config = channel[type] as Map<String, dynamic>?;
        return _buildChannelCard(context, type, config, index);
      },
    );
  }

  Widget _buildChannelCard(BuildContext context, String type, Map<String, dynamic>? config, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    final name = config?['name'] ?? type;
    final enabled = config?['enabled'] as bool? ?? false;

    IconData getChannelIcon(String type) {
      switch (type.toString().toLowerCase()) {
        case 'telegram':
          return Icons.send;
        case 'discord':
          return Icons.chat;
        case 'feishu':
        case 'lark':
          return Icons.business;
        case 'dingtalk':
          return Icons.notifications;
        case 'qq':
          return Icons.message;
        case 'wechat':
          return Icons.wechat;
        default:
          return Icons.chat;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                getChannelIcon(type),
                color: colorScheme.onSecondaryContainer,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    type,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            if (onEdit != null || onDelete != null)
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (context) => [
                  if (onEdit != null)
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('编辑'),
                        ],
                      ),
                    ),
                  if (onDelete != null)
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: Colors.red),
                          const SizedBox(width: 8),
                          const Text('删除', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                ],
                onSelected: (value) {
                  if (value == 'edit' && onEdit != null) {
                    onEdit!(type, config ?? {});
                  } else if (value == 'delete' && onDelete != null) {
                    onDelete!(type);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}