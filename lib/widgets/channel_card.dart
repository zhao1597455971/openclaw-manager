import 'package:flutter/material.dart';

class ChannelCard extends StatelessWidget {
  final String type;
  final Map<String, dynamic> config;
  final List<Map<String, dynamic>> allBindings;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ChannelCard({
    super.key,
    required this.type,
    required this.config,
    required this.allBindings,
    required this.onEdit,
    required this.onDelete,
  });

  IconData _getChannelIcon(String type) {
    switch (type.toLowerCase()) {
      case 'telegram':
        return Icons.send;
      case 'discord':
        return Icons.forum;
      case 'whatsapp':
        return Icons.chat;
      case 'slack':
        return Icons.work;
      case 'matrix':
        return Icons.hub;
      case 'openclaw-weixin':
      case 'wechat':
        return Icons.chat_bubble;
      default:
        return Icons.message;
    }
  }

  String _getChannelName(String type) {
    switch (type.toLowerCase()) {
      case 'telegram':
        return 'Telegram';
      case 'discord':
        return 'Discord';
      case 'whatsapp':
        return 'WhatsApp';
      case 'slack':
        return 'Slack';
      case 'matrix':
        return 'Matrix';
      case 'openclaw-weixin':
        return '微信';
      default:
        return type;
    }
  }

  // 获取绑定到此渠道的所有 agents
  List<Map<String, String>> _getBoundAgents() {
    final agents = <Map<String, String>>[];
    for (final binding in allBindings) {
      final match = binding['match'] as Map<String, dynamic>? ?? {};
      if (match['channel'] == type) {
        final accountId = match['accountId'] as String? ?? 'default';
        final agentId = binding['agentId'] as String? ?? '';
        if (agentId.isNotEmpty) {
          agents.add({'agentId': agentId, 'accountId': accountId});
        }
      }
    }
    return agents;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final enabled = config['enabled'] as bool? ?? false;
    final botToken = config['botToken'] as String?;
    final accounts = config['accounts'] as Map<String, dynamic>? ?? {};
    final boundAgents = _getBoundAgents();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题行
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getChannelIcon(type),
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
                        _getChannelName(type),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            enabled ? Icons.check_circle : Icons.cancel,
                            size: 16,
                            color: enabled ? Colors.green : Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            enabled ? '已启用' : '已禁用',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: enabled ? Colors.green : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('编辑'),
                          ],
                        )),
                    PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            const SizedBox(width: 8),
                            const Text('删除', style: TextStyle(color: Colors.red)),
                          ],
                        )),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit();
                        break;
                      case 'delete':
                        onDelete();
                        break;
                    }
                  },
                ),
              ],
            ),

            // Bot Token (默认)
            if (botToken != null && botToken.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.vpn_key, size: 16, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 8),
                        Text('Bot Token', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      botToken,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // 其他账号的 Bot Token
            if (accounts.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('子账号', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              ...accounts.entries.map((entry) {
                final accountId = entry.key;
                final accountConfig = entry.value as Map<String, dynamic>;
                final accountToken = accountConfig['botToken'] as String? ?? '';
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, size: 16, color: colorScheme.onSurfaceVariant),
                          const SizedBox(width: 8),
                          Text(accountId, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      if (accountToken.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        SelectableText(
                          accountToken,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],

            // 绑定的 Agents
            if (boundAgents.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('绑定的 Agents', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: boundAgents.map((agent) => Chip(
                  label: Text(
                    agent['accountId'] == 'default'
                        ? agent['agentId']!
                        : '${agent['agentId']} (${agent['accountId']})',
                    style: const TextStyle(fontSize: 12),
                  ),
                  avatar: const Icon(Icons.smart_toy, size: 16),
                  backgroundColor: colorScheme.tertiaryContainer,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
