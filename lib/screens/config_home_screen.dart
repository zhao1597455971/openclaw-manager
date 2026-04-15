import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/openclaw_provider.dart';
import '../widgets/provider_card.dart';
import '../widgets/provider_dialog.dart';
import '../widgets/channel_card.dart';
import '../widgets/fetch_models_dialog.dart';
import '../widgets/ssh_connection_dialog.dart';
import 'ssh_commands_screen.dart';

class ConfigHomeScreen extends StatefulWidget {
  const ConfigHomeScreen({super.key});

  @override
  State<ConfigHomeScreen> createState() => _ConfigHomeScreenState();
}

class _ConfigHomeScreenState extends State<ConfigHomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<OpenClawProvider>();
      await provider.initLastConfig();
      if (!mounted) {
        return;
      }

      // 首次启动引导 - 如果没有SSH设置就弹出
      if (!provider.hasSshSetup) {
        _showFirstTimeWizard(context);
      }
    });
  }

  void _showFirstTimeWizard(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.rocket_launch, size: 24),
            SizedBox(width: 8),
            Text('欢迎使用 OpenClaw Manager'),
          ],
        ),
        content: const SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('请选择你要进行的操作：'),
              SizedBox(height: 16),
              Text('1. 选择本地配置文件 - 管理已存在的 openclaw.json'),
              SizedBox(height: 8),
              Text('2. 连接 NAS - 通过 SSH 执行 OpenClaw 命令'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _selectConfigFile(context);
            },
            child: const Text('选择配置文件'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _showSshConnectionDialog(context, true);
            },
            child: const Text('连接 NAS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _buildLeftSidebar(),
          Expanded(child: _buildMainContent()),
        ],
      ),
    );
  }

  Widget _buildLeftSidebar() {
    return Consumer<OpenClawProvider>(
      builder: (context, provider, child) {
        return Container(
          width: 280,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              right: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.settings_applications,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'OpenClaw',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '配置文件管理',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton.icon(
                    onPressed: () => _selectConfigFile(context),
                    icon: const Icon(Icons.folder_open, size: 20),
                    label: const Text('选择配置文件'),
                  ),
                ),
              ),
              if (provider.selectedFilePath != null) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primaryContainer.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '已加载',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          provider.selectedFilePath!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  '导航',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              _buildNavItem(Icons.cloud, 'API 渠道', 0, provider.hasConfig),
              _buildNavItem(Icons.chat_bubble, '消息渠道', 1, provider.hasConfig),
              _buildNavItem(Icons.smart_toy, 'Agents', 2, provider.hasConfig),
              _buildNavItem(Icons.terminal, 'SSH 命令', 3, provider.hasSshSetup),
              const Spacer(),
              if (provider.hasConfig)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: () => _saveConfig(context),
                      icon: const Icon(Icons.save, size: 20),
                      label: const Text('保存配置'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, bool enabled) {
    final isSelected = _selectedIndex == index;
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? colorScheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Icon(
          icon,
          color: isSelected
              ? colorScheme.onPrimaryContainer
              : enabled
              ? colorScheme.onSurfaceVariant
              : colorScheme.onSurfaceVariant.withOpacity(0.5),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isSelected
                ? colorScheme.onPrimaryContainer
                : enabled
                ? colorScheme.onSurface
                : colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
        onTap: enabled ? () => setState(() => _selectedIndex = index) : null,
      ),
    );
  }

  Widget _buildMainContent() {
    return Consumer<OpenClawProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  provider.selectedFilePath != null ? '正在读取配置文件...' : '正在加载...',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }
        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  '加载失败',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  provider.error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _selectConfigFile(context),
                  icon: const Icon(Icons.refresh),
                  label: const Text('重新选择'),
                ),
              ],
            ),
          );
        }
        if (!provider.hasConfig) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.settings_applications,
                  size: 64,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  '请选择 OpenClaw 配置文件',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '选择 openclaw.json 开始管理',
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _selectConfigFile(context),
                  icon: const Icon(Icons.folder_open),
                  label: const Text('选择配置文件'),
                ),
              ],
            ),
          );
        }
        switch (_selectedIndex) {
          case 0:
            return _buildProviderView(context, provider);
          case 1:
            return _buildChannelView(context, provider);
          case 2:
            return _buildAgentView(context, provider);
          case 3:
            return const SshCommandsScreen();
          default:
            return const SizedBox();
        }
      },
    );
  }

  Widget _buildProviderView(BuildContext context, OpenClawProvider provider) {
    final providers = provider.providers;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'API 渠道 (${providers.length})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              FilledButton.icon(
                onPressed: () => _showAddProviderDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('添加渠道'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: providers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud,
                          size: 64,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '暂无 API 渠道',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () => _showAddProviderDialog(context),
                          icon: const Icon(Icons.add),
                          label: const Text('添加 API 渠道'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: providers.length,
                    itemBuilder: (context, index) {
                      final p = providers[index];
                      return ProviderCard(
                        provider: p,
                        onEdit: () =>
                            _showEditProviderDialog(context, p['id'], p),
                        onDelete: () =>
                            _confirmDeleteProvider(context, p['id']),
                        onFetchModels: () => _showFetchModelsDialog(context, p),
                        onTestModel: (modelId) =>
                            _testModel(context, p, modelId),
                        onDeleteModel: (modelId) =>
                            _confirmDeleteModel(context, p['id'], modelId),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelView(BuildContext context, OpenClawProvider provider) {
    final channels = provider.channels;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '消息渠道 (${channels.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: channels.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble,
                          size: 64,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '暂无消息渠道',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: channels.length,
                    itemBuilder: (context, index) {
                      final c = channels[index];
                      final channelType = c['type'];
                      return ChannelCard(
                        type: channelType,
                        config: c['config'],
                        allBindings: provider.bindings,
                        onEdit: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('编辑功能开发中...')),
                          );
                        },
                        onDelete: () =>
                            _confirmDeleteChannel(context, channelType),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentView(BuildContext context, OpenClawProvider provider) {
    final agents = provider.agents;
    final allowedModels = provider.agentAllowedModelIds;
    final defaultPrimaryModel = provider.agentsDefaultPrimaryModel;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Agents (${agents.length})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: () => _showAgentModelsDialog(context, provider),
                icon: const Icon(Icons.psychology, size: 18),
                label: const Text('管理模型目录'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'agents.defaults.model.primary',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '全局默认模型来自 agents.defaults.models。每个 agent 可以单独覆盖，也可以继承这里的值。',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 360,
                    child: _buildModelDropdown(
                      context: context,
                      value: defaultPrimaryModel,
                      models: allowedModels,
                      hint: '先在模型目录中添加模型',
                      onChanged: (newModel) {
                        if (newModel == null) return;
                        provider.updateAgentsDefaultPrimaryModel(newModel);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('默认模型已更新为: $newModel'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: agents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.smart_toy,
                          size: 64,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '暂无 Agents',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: agents.length,
                    itemBuilder: (context, index) {
                      final agent = agents[index];
                      final agentId = agent['id'] ?? '';
                      final agentName = agent['name'] ?? agentId;
                      final primaryModel = provider.getAgentPrimaryModel(
                        agentId,
                      );
                      const inheritValue = '__inherit__';
                      final selectedValue = primaryModel.isEmpty
                          ? inheritValue
                          : primaryModel;
                      final dropdownModels = [inheritValue, ...allowedModels];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                child: Text(
                                  agentId.isNotEmpty
                                      ? agentId[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      agentName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'ID: $agentId',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              // 默认模型切换
                              SizedBox(
                                width: 320,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.psychology,
                                          size: 16,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'agent默认模型',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    _buildModelDropdown(
                                      context: context,
                                      value:
                                          dropdownModels.contains(selectedValue)
                                          ? selectedValue
                                          : inheritValue,
                                      models: dropdownModels,
                                      hint: '先在模型目录中添加模型',
                                      inheritLabel: '继承全局默认',
                                      onChanged: (newModel) {
                                        if (newModel == null) return;
                                        if (newModel == inheritValue) {
                                          _clearAgentModelOverride(
                                            agentId,
                                            provider,
                                          );
                                          return;
                                        }
                                        _switchAgentModel(
                                          agentId,
                                          newModel,
                                          provider,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ========== 操作方法 ==========

  Future<void> _selectConfigFile(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      dialogTitle: '选择 OpenClaw 配置文件',
      allowMultiple: false,
    );
    if (result != null && result.files.isNotEmpty && context.mounted) {
      final path = result.files.first.path;
      if (path != null && (path.endsWith('.json') || path.endsWith('.json5'))) {
        await context.read<OpenClawProvider>().loadConfig(path);
      }
    }
  }

  void _showSshConnectionDialog(BuildContext context, bool isFirstTime) {
    showDialog(
      context: context,
      builder: (context) => SshConnectionDialog(
        isFirstTime: isFirstTime,
        onConnect: (host, port, username, password, containerName) async {
          final provider = context.read<OpenClawProvider>();
          await provider.connectSsh(
            host,
            port,
            username,
            password,
            containerName,
          );
          if (provider.error != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(provider.error!),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _saveConfig(BuildContext context) async {
    final provider = context.read<OpenClawProvider>();
    final success = await provider.saveConfig();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? '配置已保存（已自动备份）' : '保存失败: ${provider.error}'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _showAddProviderDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ProviderDialog(
        onSave: (id, config) =>
            context.read<OpenClawProvider>().addProvider(id, config),
      ),
    );
  }

  void _showEditProviderDialog(
    BuildContext context,
    String id,
    Map<String, dynamic> provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => ProviderDialog(
        providerId: id,
        provider: provider,
        onSave: (newId, config) {
          final p = context.read<OpenClawProvider>();
          if (newId != id) {
            p.removeProvider(id);
            p.addProvider(newId, config);
          } else {
            p.updateProvider(id, config);
          }
        },
      ),
    );
  }

  Future<void> _confirmDeleteProvider(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除 API 渠道 "$id" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<OpenClawProvider>().removeProvider(id);
    }
  }

  void _showFetchModelsDialog(
    BuildContext context,
    Map<String, dynamic> provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => FetchModelsDialog(
        provider: provider,
        onAddModels: (models) {
          context.read<OpenClawProvider>().addModelsToProvider(
            provider['id'],
            models,
          );
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('已添加 ${models.length} 个模型'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _testModel(
    BuildContext context,
    Map<String, dynamic> provider,
    String modelId,
  ) async {
    late OverlayEntry overlay;
    overlay = OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: () => overlay.remove(),
        child: Container(
          color: Colors.black54,
          child: Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    const Text('测试连接中... (点击空白处取消)'),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => overlay.remove(),
                      child: const Text('取消'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(overlay);

    try {
      final providerObj = context.read<OpenClawProvider>();
      final error = await providerObj
          .testModel(provider, modelId)
          .timeout(const Duration(seconds: 30), onTimeout: () => '连接超时 (30秒)');

      overlay.remove();

      if (context.mounted) {
        final message = error == null
            ? '✓ 模型 $modelId 连接成功'
            : '✗ 模型 $modelId 连接失败: $error';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: error == null ? Colors.green : Colors.red,
            duration: error == null
                ? const Duration(seconds: 2)
                : const Duration(seconds: 8),
            action: SnackBarAction(
              label: '复制',
              textColor: Colors.white,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: message));
              },
            ),
          ),
        );
      }
    } catch (e) {
      overlay.remove();
      if (context.mounted) {
        final message = '✗ 模型 $modelId 连接失败: ${e.toString()}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 8),
            action: SnackBarAction(
              label: '复制',
              textColor: Colors.white,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: message));
              },
            ),
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteModel(
    BuildContext context,
    String providerId,
    String modelId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要从渠道中移除模型 "$modelId" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<OpenClawProvider>().removeModelFromProvider(
        providerId,
        modelId,
      );
    }
  }

  void _switchAgentModel(
    String agentId,
    String newModel,
    OpenClawProvider provider,
  ) {
    provider.updateAgentModel(agentId, newModel);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Agent 已覆盖为: $newModel'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _clearAgentModelOverride(String agentId, OpenClawProvider provider) {
    provider.clearAgentModelOverride(agentId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Agent 已恢复为继承全局默认模型'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _confirmDeleteChannel(BuildContext context, String type) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除消息渠道 "$type" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<OpenClawProvider>().removeChannel(type);
    }
  }

  Future<void> _showAgentModelsDialog(
    BuildContext context,
    OpenClawProvider provider,
  ) async {
    final allProviders = provider.providers;
    final agentDefaultModels = provider.agentDefaultModels;

    final availableModels = <Map<String, dynamic>>[];
    for (final p in allProviders) {
      final providerId = p['id'];
      final providerName = p['name'] ?? providerId;
      final models = (p['models'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      for (final m in models) {
        final modelId = m['id'] as String? ?? '';
        if (modelId.isNotEmpty) {
          availableModels.add({
            'id': modelId,
            'fullId': '$providerId/$modelId',
            'providerName': providerName,
          });
        }
      }
    }

    if (availableModels.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('没有可用的模型，请先添加 API 渠道并获取模型')));
      return;
    }

    if (!context.mounted) return;

    await showDialog(
      context: context,
      builder: (ctx) => _AgentModelsDialog(
        availableModels: availableModels,
        currentModels: agentDefaultModels,
        onSave: (models) {
          provider.replaceAgentDefaultModels(models);
          final primaryModel = provider.agentsDefaultPrimaryModel;
          if (primaryModel.isNotEmpty && !models.containsKey(primaryModel)) {
            final firstModel = models.keys.cast<String?>().firstWhere(
              (item) => item != null && item.isNotEmpty,
              orElse: () => null,
            );
            if (firstModel != null) {
              provider.updateAgentsDefaultPrimaryModel(firstModel);
            } else {
              provider.clearAgentsDefaultPrimaryModel();
            }
          }
        },
      ),
    );
  }

  Widget _buildModelDropdown({
    required BuildContext context,
    required String value,
    required List<String> models,
    required String hint,
    required ValueChanged<String?> onChanged,
    String? inheritLabel,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: models.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  hint,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              )
            : DropdownButton<String>(
                value: models.contains(value) ? value : null,
                isExpanded: true,
                underline: const SizedBox(),
                isDense: true,
                hint: Text(hint, style: const TextStyle(fontSize: 13)),
                items: models
                    .map(
                      (model) => DropdownMenuItem(
                        value: model,
                        child: Text(
                          inheritLabel != null && model == '__inherit__'
                              ? inheritLabel
                              : model,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
      ),
    );
  }
}

class _AgentModelsDialog extends StatefulWidget {
  final List<Map<String, dynamic>> availableModels;
  final Map<String, dynamic> currentModels;
  final Function(Map<String, dynamic>) onSave;

  const _AgentModelsDialog({
    required this.availableModels,
    required this.currentModels,
    required this.onSave,
  });

  @override
  State<_AgentModelsDialog> createState() => _AgentModelsDialogState();
}

class _AgentModelsDialogState extends State<_AgentModelsDialog> {
  late Map<String, dynamic> _selectedModels;

  @override
  void initState() {
    super.initState();
    _selectedModels = Map<String, dynamic>.from(widget.currentModels);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.psychology),
          SizedBox(width: 8),
          Text('管理 agents.defaults.models'),
        ],
      ),
      content: SizedBox(
        width: 500,
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('从以下模型中选择，添加到默认模型列表：', style: TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: widget.availableModels.length,
                itemBuilder: (listContext, index) {
                  final model = widget.availableModels[index];
                  final fullId = model['fullId'] as String;
                  final isSelected = _selectedModels.containsKey(fullId);

                  return CheckboxListTile(
                    title: Text(fullId, style: const TextStyle(fontSize: 13)),
                    subtitle: Text('Provider: ${model['providerName']}'),
                    value: isSelected,
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedModels[fullId] = {};
                        } else {
                          _selectedModels.remove(fullId);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            widget.onSave(_selectedModels);
            Navigator.pop(context);
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}
