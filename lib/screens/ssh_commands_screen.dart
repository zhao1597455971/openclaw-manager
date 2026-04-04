import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/openclaw_provider.dart';
import '../widgets/ssh_connection_dialog.dart';
import '../services/app_logger.dart';

class SshCommandsScreen extends StatelessWidget {
  const SshCommandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<OpenClawProvider>(
      builder: (context, provider, child) {
        if (!provider.hasSshSetup) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.terminal, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                const SizedBox(height: 16),
                Text('未设置 SSH 连接', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('请先配置 NAS SSH 连接信息', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _showSshDialog(context),
                  icon: const Icon(Icons.dns),
                  label: const Text('设置 SSH 连接'),
                ),
              ],
            ),
          );
        } else if (!provider.isSshConnected) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                const SizedBox(height: 16),
                Text('连接已断开', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('点击下方按钮重新连接 NAS', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _reconnectSsh(context, provider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('重新连接'),
                ),
              ],
            ),
          );
        } else {
          return _buildConnectedView(context, provider);
        }
      },
    );
  }

  Future<void> _reconnectSsh(BuildContext context, OpenClawProvider provider) async {
    final prefs = await SharedPreferences.getInstance();
    final savedHost = prefs.getString('ssh_host');
    final savedPort = prefs.getInt('ssh_port');
    final savedUser = prefs.getString('ssh_username');
    final savedPass = prefs.getString('ssh_password');
    final savedContainer = prefs.getString('ssh_container') ?? 'openclaw';

    if (savedHost != null && savedUser != null && savedPass != null) {
      await provider.connectSsh(savedHost, savedPort ?? 22, savedUser, savedPass, savedContainer);
      if (provider.error != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error!), backgroundColor: Colors.red),
        );
      }
    } else if (context.mounted) {
      _showSshDialog(context);
    }
  }

  void _showSshDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => SshConnectionDialog(
        isFirstTime: false,
        onConnect: (host, port, username, password, containerName) async {
          final provider = context.read<OpenClawProvider>();
          await provider.connectSsh(host, port, username, password, containerName);
          if (provider.error != null && ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text(provider.error!), backgroundColor: Colors.red),
            );
          }
        },
      ),
    );
  }

  Future<void> _confirmDisconnect(BuildContext context, OpenClawProvider provider) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出 SSH 连接吗？退出后将清除保存的账号信息。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确定退出'),
          ),
        ],
      ),
    );
    
    if (result == true && context.mounted) {
      await provider.clearSshSettings();
    }
  }

  Widget _buildConnectedView(BuildContext context, OpenClawProvider provider) {
    final commands = [
      ('restartGateway', Icons.refresh, '重启 Gateway', 'openclaw gateway restart', Colors.orange),
      ('logs', Icons.article, '查看日志', 'openclaw logs --limit 100', Colors.blue),
      ('health', Icons.favorite, '健康检查', 'openclaw gateway health', Colors.green),
      ('version', Icons.info, '版本信息', 'openclaw --version', Colors.purple),
      ('status', Icons.play_circle, '服务状态', 'openclaw status', Colors.teal),
      ('channels', Icons.list, '渠道列表', 'openclaw channels list', Colors.indigo),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[600], size: 20),
              const SizedBox(width: 8),
              Text('已连接到 ${provider.sshHost}:${provider.sshPort}', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Consumer<OpenClawProvider>(
                builder: (context, provider, child) {
                  return IconButton(
                    icon: Icon(AppLogger().enabled ? Icons.bug_report : Icons.bug_report_outlined),
                    tooltip: AppLogger().enabled ? '关闭日志' : '开启日志',
                    onPressed: () async {
                      await AppLogger().toggleEnabled();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(AppLogger().enabled ? '日志已开启' : '日志已关闭')),
                        );
                      }
                    },
                  );
                },
              ),
              TextButton.icon(
                onPressed: () => _confirmDisconnect(context, provider),
                icon: const Icon(Icons.logout),
                label: const Text('退出登录'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('OpenClaw 命令', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ...commands.map((cmd) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _CommandCard(
              icon: cmd.$2,
              title: cmd.$3,
              subtitle: cmd.$4,
              color: cmd.$5,
              onTap: () => _executeCommand(context, provider, cmd.$1),
            ),
          )),
        ],
      ),
    );
  }

  Future<void> _executeCommand(BuildContext context, OpenClawProvider provider, String command) async {
    final titleMap = {
      'restartGateway': '重启 Gateway',
      'logs': '查看日志',
      'health': '健康检查',
      'version': '版本信息',
      'status': '服务状态',
      'channels': '渠道列表',
    };
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('正在执行命令...'),
          ],
        ),
      ),
    );
    
    String? result;
    String? error;
    
    try {
      switch (command) {
        case 'restartGateway':
          result = await provider.restartGateway();
          break;
        case 'logs':
          result = await provider.viewLogs();
          break;
        case 'health':
          result = await provider.health();
          break;
        case 'version':
          result = await provider.version();
          break;
        case 'status':
          result = await provider.status();
          break;
        case 'channels':
          result = await provider.listChannels();
          break;
      }
    } catch (e) {
      error = e.toString();
    }
    
    if (!context.mounted) return;
    
    Navigator.pop(context);
    
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('执行失败: $error'), backgroundColor: Colors.red),
      );
      return;
    }
    
    if (result == null || result.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('命令执行完成，但无输出'), backgroundColor: Colors.orange),
      );
      return;
    }
    
    _showResultDialog(context, command, result);
  }

  void _showResultDialog(BuildContext context, String command, String? result) {
    final title = {
      'restartGateway': '重启 Gateway',
      'logs': '日志',
      'health': '健康检查',
      'version': '版本信息',
      'status': '服务状态',
      'channels': '渠道列表',
    }[command] ?? command;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 500,
          height: 300,
          child: SingleChildScrollView(
            child: SelectableText(
              result ?? '无输出',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}

class _CommandCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _CommandCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
