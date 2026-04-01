import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/openclaw_provider.dart';

class FetchModelsDialog extends StatefulWidget {
  final Map<String, dynamic> provider;
  final Function(List<Map<String, dynamic>> models) onAddModels;

  const FetchModelsDialog({
    super.key,
    required this.provider,
    required this.onAddModels,
  });

  @override
  State<FetchModelsDialog> createState() => _FetchModelsDialogState();
}

class _FetchModelsDialogState extends State<FetchModelsDialog> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _fetchedModels = [];
  List<Map<String, dynamic>> _filteredModels = [];
  final Set<String> _selectedIds = {};
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchModels();
    _searchController.addListener(_filterModels);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterModels() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredModels = _fetchedModels
          .where((m) => (m['id'] as String).toLowerCase().contains(query))
          .toList();
    });
  }

  Future<void> _fetchModels() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final providerObj = context.read<OpenClawProvider>();
      final models = await providerObj.fetchModelsFromProvider(widget.provider);
      setState(() {
        _fetchedModels = models;
        _filteredModels = models;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final providerName = widget.provider['name'] ?? widget.provider['id'];

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.cloud_download),
          const SizedBox(width: 8),
          Expanded(child: Text('获取模型 - $providerName')),
        ],
      ),
      content: SizedBox(
        width: 500,
        height: 450,
        child: _buildContent(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
        if (!_isLoading && _error == null && _filteredModels.isNotEmpty)
          FilledButton.icon(
            onPressed: _selectedIds.isEmpty ? null : _addSelectedModels,
            icon: const Icon(Icons.add, size: 18),
            label: Text('添加选中 (${_selectedIds.length})'),
          ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('正在获取模型列表...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(onPressed: _fetchModels, icon: const Icon(Icons.refresh), label: const Text('重试')),
          ],
        ),
      );
    }

    if (_fetchedModels.isEmpty) {
      return const Center(child: Text('未获取到模型'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 搜索框
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: '搜索模型...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear), onPressed: () => _searchController.clear())
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(height: 8),
        // 统计和全选
        Row(
          children: [
            Text('共 ${_fetchedModels.length} 个模型', style: Theme.of(context).textTheme.bodySmall),
            if (_filteredModels.length != _fetchedModels.length)
              Text(' (筛选: ${_filteredModels.length})', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
            const Spacer(),
            TextButton(
              onPressed: () => setState(() {
                if (_selectedIds.length == _filteredModels.length) {
                  _selectedIds.clear();
                } else {
                  _selectedIds.addAll(_filteredModels.map((m) => m['id']));
                }
              }),
              child: Text(_selectedIds.length == _filteredModels.length ? '取消全选' : '全选'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // 模型列表
        Expanded(
          child: ListView.builder(
            itemCount: _filteredModels.length,
            itemBuilder: (context, index) {
              final model = _filteredModels[index];
              final id = model['id'] ?? '';
              final isSelected = _selectedIds.contains(id);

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
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              );
            },
          ),
        ),
      ],
    );
  }

  void _addSelectedModels() {
    final selectedModels = _filteredModels.where((m) => _selectedIds.contains(m['id'])).toList();
    widget.onAddModels(selectedModels);
    Navigator.pop(context);
  }
}
