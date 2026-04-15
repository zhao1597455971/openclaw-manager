import 'package:flutter/material.dart';

class ProviderDialog extends StatefulWidget {
  final String? providerId;
  final Map<String, dynamic>? provider;
  final Function(String id, Map<String, dynamic> config) onSave;

  const ProviderDialog({
    super.key,
    this.providerId,
    this.provider,
    required this.onSave,
  });

  @override
  State<ProviderDialog> createState() => _ProviderDialogState();
}

class _ProviderDialogState extends State<ProviderDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _idController;
  late TextEditingController _nameController;
  late TextEditingController _baseUrlController;
  late TextEditingController _apiKeyController;
  late TextEditingController _modelsController;
  String _selectedApi = 'openai-completions';

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.providerId ?? '');
    _nameController = TextEditingController(text: widget.provider?['name'] ?? '');
    _baseUrlController = TextEditingController(text: widget.provider?['baseUrl'] ?? '');
    _apiKeyController = TextEditingController(text: widget.provider?['apiKey'] ?? '');
    _selectedApi = widget.provider?['api'] ?? 'openai-completions';

    // 格式化 models 数组为文本
    final models = widget.provider?['models'] as List?;
    if (models != null && models.isNotEmpty) {
      final modelLines = models.map((m) {
        final id = m['id'] ?? '';
        final input = (m['input'] as List?)?.join(',') ?? 'text';
        final reasoning = m['reasoning'] == true ? ',reasoning' : '';
        return '$id|$input$reasoning';
      }).join('\n');
      _modelsController = TextEditingController(text: modelLines);
    } else {
      _modelsController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _modelsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.providerId != null;

    return AlertDialog(
      title: Text(isEdit ? '编辑 API 渠道' : '添加 API 渠道'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _idController,
                  decoration: const InputDecoration(
                    labelText: '渠道 ID',
                    hintText: '例如: openai, anthropic, dcai',
                    prefixIcon: Icon(Icons.tag),
                    helperText: '唯一标识符，用于配置文件中引用',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return '请输入渠道 ID';
                    if (value.contains(' ') || value.contains('/')) return 'ID 不能包含空格或斜杠';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: '显示名称 (可选)',
                    hintText: 'OpenAI, Anthropic',
                    prefixIcon: Icon(Icons.label),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _baseUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Base URL',
                    hintText: 'https://api.openai.com/v1',
                    prefixIcon: Icon(Icons.link),
                    helperText: 'API 基础 URL',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return '请输入 Base URL';
                    if (!value.startsWith('http')) return 'URL 必须以 http 或 https 开头';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _apiKeyController,
                  decoration: const InputDecoration(
                    labelText: 'API Key',
                    hintText: 'sk-xxxxx',
                    prefixIcon: Icon(Icons.key),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return '请输入 API Key';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedApi,
                  decoration: const InputDecoration(
                    labelText: 'API 类型',
                    prefixIcon: Icon(Icons.api),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'openai-completions', child: Text('OpenAI Completions')),
                    DropdownMenuItem(value: 'anthropic-completions', child: Text('Anthropic Completions')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedApi = value);
                  },
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, size: 18, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 8),
                          Text('模型列表', style: TextStyle(fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.primary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '添加渠道后，点击"获取模型"按钮自动从 API 获取模型列表，无需手动输入。',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
        FilledButton(onPressed: _saveProvider, child: Text(isEdit ? '更新' : '添加')),
      ],
    );
  }

  void _saveProvider() {
    if (!_formKey.currentState!.validate()) return;

    final modelsText = _modelsController.text.trim();
    final models = <Map<String, dynamic>>[];

    // 解析模型列表（如果有的话）
    for (final line in modelsText.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      final parts = trimmed.split('|');
      final modelId = parts[0].trim();
      if (modelId.isEmpty) continue;

      final input = <String>['text'];
      bool reasoning = false;

      if (parts.length > 1) {
        final flags = parts[1].split(',').map((s) => s.trim()).toList();
        input.clear();
        for (final f in flags) {
          if (f == 'reasoning') {
            reasoning = true;
          } else if (f == 'text' || f == 'image') {
            input.add(f);
          }
        }
        if (input.isEmpty) input.add('text');
      }

      models.add({
        'id': modelId,
        'name': modelId,
        'input': input,
        if (reasoning) 'reasoning': true,
      });
    }

    final config = {
      'baseUrl': _baseUrlController.text.trim(),
      'apiKey': _apiKeyController.text.trim(),
      'api': _selectedApi,
      if (models.isNotEmpty) 'models': models,
    };

    widget.onSave(_idController.text.trim(), config);
    Navigator.pop(context);
  }
}
