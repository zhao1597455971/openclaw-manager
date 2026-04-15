import 'package:flutter/material.dart';

class AddProviderDialog extends StatefulWidget {
  final String? providerId;
  final Map<String, dynamic>? provider;
  final Function(String id, Map<String, dynamic> providerConfig) onSave;

  const AddProviderDialog({
    super.key,
    this.providerId,
    this.provider,
    required this.onSave,
  });

  @override
  State<AddProviderDialog> createState() => _AddProviderDialogState();
}

class _AddProviderDialogState extends State<AddProviderDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _idController;
  late TextEditingController _nameController;
  late TextEditingController _baseUrlController;
  late TextEditingController _apiKeyController;
  late TextEditingController _modelController;
  String _selectedType = 'openai';

  final Map<String, String> _providerTypeMap = {
    'openai': 'OpenAI',
    'anthropic': 'Anthropic',
    'deepseek': 'DeepSeek',
    'minimax': 'MiniMax',
    'qwen': '阿里通义',
    'moonshot': 'Moonshot',
    'ollama': 'Ollama',
    'google': 'Google',
    'azure': 'Azure',
    'custom': 'Custom',
  };

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.providerId ?? '');
    _nameController = TextEditingController(text: widget.provider?['name'] ?? '');
    _baseUrlController = TextEditingController(text: widget.provider?['baseUrl'] ?? '');
    _apiKeyController = TextEditingController(text: widget.provider?['apiKey'] ?? '');
    _modelController = TextEditingController(text: widget.provider?['model'] ?? '');
    _selectedType = widget.provider?['type'] ?? 'openai';
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.provider == null ? '添加 API 渠道' : '编辑 API 渠道'),
      content: SizedBox(
        width: 450,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _idController,
                  decoration: const InputDecoration(
                    labelText: '渠道 ID',
                    hintText: '例如: openai, anthropic, my-provider',
                    prefixIcon: Icon(Icons.tag),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入渠道 ID';
                    }
                    if (value.contains(' ')) {
                      return 'ID 不能包含空格';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: '显示名称',
                    hintText: '输入显示名称',
                    prefixIcon: Icon(Icons.label),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入名称';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: '类型',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: _providerTypeMap.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _baseUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Base URL',
                    hintText: 'https://api.openai.com/v1',
                    prefixIcon: Icon(Icons.link),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入 Base URL';
                    }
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
                    if (value == null || value.isEmpty) {
                      return '请输入 API Key';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          '添加渠道后，点击"获取模型"按钮自动获取模型列表',
                          style: TextStyle(fontSize: 12),
                        ),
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
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _saveProvider,
          child: const Text('保存'),
        ),
      ],
    );
  }

  void _saveProvider() {
    if (_formKey.currentState!.validate()) {
      final providerConfig = {
        'name': _nameController.text,
        'type': _selectedType,
        'baseUrl': _baseUrlController.text,
        'apiKey': _apiKeyController.text,
        if (_modelController.text.isNotEmpty) 'model': _modelController.text,
      };
      widget.onSave(_idController.text, providerConfig);
      Navigator.pop(context);
    }
  }
}