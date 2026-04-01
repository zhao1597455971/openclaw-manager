import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/openclaw_provider.dart';

class SelectModelsDialog extends StatefulWidget {
  final Map<String, dynamic> provider;
  final Function(List<Map<String, dynamic>> models) onAddModels;

  const SelectModelsDialog({
    super.key,
    required this.provider,
    required this.onAddModels,
  });

  @override
  State<SelectModelsDialog> createState() => _SelectModelsDialogState();
}

class _SelectModelsDialogState extends State<SelectModelsDialog> {
  final Set<String> _selectedIds = {};
  List<Map<String, dynamic>> _availableModels = [];

  @override
  void initState() {
    super.initState();
    _loadAvailableModels();
  }

  void _loadAvailableModels() {
    final providerObj = context.read<OpenClawProvider>();
    final currentProviderId = widget.provider['id'];
    final currentModels = (widget.provider['models'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final currentModelIds = currentModels.map((m) => m['id']).toSet();

    // 收集其他 provider 的模型
    final allModels = <Map<String, dynamic>>[];
    for (final p in providerObj.providers) {
      if (p['id'] == currentProviderId) continue;
      final models = (p['models'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      for (final m in models) {
        if (!currentModelIds.contains(m['id'])) {
          allModels.add({
            'id': m['id'],
            'name': m['name'] ?? m['id'],
            'input': m['input'] ?? ['text'],
            if (m['reasoning'] == true) 'reasoning': true,
            'fromProvider': p['id'],
          });
        }
      }
    }

    setState(() {
      _availableModels = allModels;
    });
  }

  @override
  Widget build(BuildContext context) {
    final providerName = widget.provider['name'] ?? widget.provider['id'];

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.list),
          const SizedBox(width: 8),
          Expanded(child: Text('选择模型 - $providerName')),
        ],
      ),
      content: SizedBox(
        width: 500,
        height: 400,
        child: _availableModels.isEmpty
            ? const Center(child: Text('没有可添加的模型'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('共 ${_availableModels.length} 个可选模型'),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setState(() {
                          if (_selectedIds.length == _availableModels.length) {
                            _selectedIds.clear();
                          } else {
                            _selectedIds.addAll(_availableModels.map((m) => m['id']));
                          }
                        }),
                        child: Text(_selectedIds.length == _availableModels.length ? '取消全选' : '全选'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _availableModels.length,
                      itemBuilder: (context, index) {
                        final model = _availableModels[index];
                        final id = model['id'] ?? '';
                        final isSelected = _selectedIds.contains(id);
                        final fromProvider = model['fromProvider'] ?? '';

                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (v) {
                            setState(() {
                              if (v == true) {
                                _selectedIds.add(id);
                              } else {
                                _selectedIds.remove(id);
                              }
                            });
                          },
                          title: Text(id, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
                          subtitle: Text('来自: $fromProvider', style: const TextStyle(fontSize: 11)),
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
        if (_availableModels.isNotEmpty)
          FilledButton.icon(
            onPressed: _selectedIds.isEmpty ? null : _addSelectedModels,
            icon: const Icon(Icons.add, size: 18),
            label: Text('添加选中 (${_selectedIds.length})'),
          ),
      ],
    );
  }

  void _addSelectedModels() {
    final selectedModels = _availableModels.where((m) => _selectedIds.contains(m['id'])).toList();
    widget.onAddModels(selectedModels);
    Navigator.pop(context);
  }
}
