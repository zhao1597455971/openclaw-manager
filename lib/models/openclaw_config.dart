import 'dart:convert';
import 'dart:io';

class OpenClawConfig {
  Map<String, dynamic> config;
  String filePath;

  OpenClawConfig({required this.config, required this.filePath});

  static Future<OpenClawConfig> loadFromFile(String path) async {
    final file = File(path);
    if (!await file.exists()) throw Exception('配置文件不存在: $path');
    final content = await file.readAsString();
    final config = json.decode(content) as Map<String, dynamic>;
    return OpenClawConfig(config: config, filePath: path);
  }

  Future<void> save() async {
    final file = File(filePath);
    final encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(config));
  }

  Future<String> backup() async {
    final file = File(filePath);
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final backupPath = '$filePath.bak.$timestamp';
    await file.copy(backupPath);
    return backupPath;
  }

  // ========== Models/Providers ==========
  Map<String, dynamic> get models => config['models'] as Map<String, dynamic>? ?? {};
  Map<String, dynamic> get providers => models['providers'] as Map<String, dynamic>? ?? {};

  List<Map<String, dynamic>> getProviderList() {
    return providers.entries.map((e) {
      final data = e.value as Map<String, dynamic>;
      return {
        'id': e.key,
        'name': data['name'] ?? e.key,
        'baseUrl': data['baseUrl'] ?? '',
        'apiKey': data['apiKey'] ?? '',
        'api': data['api'] ?? 'openai-completions',
        'models': data['models'] ?? [],
      };
    }).toList();
  }

  void addProvider(String id, Map<String, dynamic> providerConfig) {
    final m = Map<String, dynamic>.from(models);
    final p = Map<String, dynamic>.from(providers);
    p[id] = providerConfig;
    m['providers'] = p;
    config['models'] = m;
  }

  void updateProvider(String id, Map<String, dynamic> providerConfig) {
    final m = Map<String, dynamic>.from(models);
    final p = Map<String, dynamic>.from(providers);
    p[id] = providerConfig;
    m['providers'] = p;
    config['models'] = m;
  }

  void removeProvider(String id) {
    final m = Map<String, dynamic>.from(models);
    final p = Map<String, dynamic>.from(providers);
    p.remove(id);
    m['providers'] = p;
    config['models'] = m;
  }

  // 添加模型到 provider
  void addModelsToProvider(String providerId, List<Map<String, dynamic>> newModels) {
    final m = Map<String, dynamic>.from(models);
    final p = Map<String, dynamic>.from(providers);
    final provider = Map<String, dynamic>.from(p[providerId] as Map<String, dynamic>);
    final existingModels = (provider['models'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    // 去重添加
    final existingIds = existingModels.map((e) => e['id']).toSet();
    for (final model in newModels) {
      if (!existingIds.contains(model['id'])) {
        existingModels.add(model);
        existingIds.add(model['id']);
      }
    }

    provider['models'] = existingModels;
    p[providerId] = provider;
    m['providers'] = p;
    config['models'] = m;
  }

  // 从 provider 移除模型
  void removeModelFromProvider(String providerId, String modelId) {
    final m = Map<String, dynamic>.from(models);
    final p = Map<String, dynamic>.from(providers);
    final provider = Map<String, dynamic>.from(p[providerId] as Map<String, dynamic>);
    final existingModels = (provider['models'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    existingModels.removeWhere((e) => e['id'] == modelId);

    provider['models'] = existingModels;
    p[providerId] = provider;
    m['providers'] = p;
    config['models'] = m;
  }

  // ========== Channels ==========
  Map<String, dynamic> get channels => config['channels'] as Map<String, dynamic>? ?? {};

  List<Map<String, dynamic>> getChannelList() {
    return channels.entries.map((e) => {
      'type': e.key,
      'config': e.value as Map<String, dynamic>? ?? {},
    }).toList();
  }

  void removeChannel(String type) {
    final chans = Map<String, dynamic>.from(channels);
    chans.remove(type);
    config['channels'] = chans;
  }

  // 获取指定渠道的绑定
  List<Map<String, dynamic>> getBindingsForChannel(String channelType) {
    final bindings = config['bindings'] as List<dynamic>? ?? [];
    return bindings
        .where((b) {
          final match = b['match'] as Map<String, dynamic>? ?? {};
          return match['channel'] == channelType;
        })
        .cast<Map<String, dynamic>>()
        .toList();
  }

  // 获取所有绑定
  List<Map<String, dynamic>> getBindings() {
    final bindings = config['bindings'] as List<dynamic>? ?? [];
    return bindings.cast<Map<String, dynamic>>();
  }

  // ========== Agents ==========
  Map<String, dynamic> get agents => config['agents'] as Map<String, dynamic>? ?? {};
  Map<String, dynamic> get agentsDefaults => agents['defaults'] as Map<String, dynamic>? ?? {};

  List<Map<String, dynamic>> getAgentList() {
    final list = agents['list'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  // 更新 agent 默认模型
  void updateAgentModel(String agentId, String newModel) {
    final a = Map<String, dynamic>.from(agents);
    final list = (a['list'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    for (final agent in list) {
      if (agent['id'] == agentId) {
        final modelConfig = Map<String, dynamic>.from(agent['model'] as Map<String, dynamic>? ?? {});
        modelConfig['primary'] = newModel;
        agent['model'] = modelConfig;
        break;
      }
    }

    a['list'] = list;
    config['agents'] = a;
  }

  Map<String, dynamic> get gateway => config['gateway'] as Map<String, dynamic>? ?? {};
}
