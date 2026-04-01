import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/openclaw_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OpenClawProvider extends ChangeNotifier {
  OpenClawConfig? _config;
  bool _isLoading = false;
  String? _error;
  String? _selectedFilePath;

  OpenClawConfig? get config => _config;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedFilePath => _selectedFilePath;
  bool get hasConfig => _config != null;

  // 记住上次文件路径
  static const _lastFileKey = 'last_config_file';

  // 初始化时加载上次的配置文件
  Future<void> initLastConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastPath = prefs.getString(_lastFileKey);
      if (lastPath != null) {
        final file = File(lastPath);
        if (await file.exists()) {
          await loadConfig(lastPath);
        }
      }
    } catch (e) {
      // 静默失败
    }
  }

  Future<void> loadConfig(String path) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _config = await OpenClawConfig.loadFromFile(path);
      _selectedFilePath = path;
      _error = null;
      // 保存路径
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastFileKey, path);
    } catch (e) {
      _error = e.toString();
      _config = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveConfig() async {
    if (_config == null) return false;
    try {
      await _config!.backup();
      await _config!.save();
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = '保存失败: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // 测试 provider 连接
  Future<String?> testProviderConnection(Map<String, dynamic> provider) async {
    final baseUrl = provider['baseUrl'] as String? ?? '';
    final apiKey = provider['apiKey'] as String? ?? '';
    if (baseUrl.isEmpty) return 'Base URL 不能为空';
    try {
      final url = baseUrl.endsWith('/') ? '${baseUrl}v1/models' : '$baseUrl/v1/models';
      final uri = Uri.parse(url);
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 10);
      final request = await client.getUrl(uri);
      if (apiKey.isNotEmpty) request.headers.set('Authorization', 'Bearer $apiKey');
      request.headers.set('Content-Type', 'application/json');
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();
      if (response.statusCode == 200) {
        return null;
      } else {
        return 'HTTP ${response.statusCode}: ${body.length > 100 ? body.substring(0, 100) : body}';
      }
    } catch (e) {
      return '连接失败: ${e.toString()}';
    }
  }

  // 测试单个模型
  Future<String?> testModel(Map<String, dynamic> provider, String modelId) async {
    final baseUrl = provider['baseUrl'] as String? ?? '';
    final apiKey = provider['apiKey'] as String? ?? '';
    if (baseUrl.isEmpty) return 'Base URL 不能为空';
    try {
      final url = baseUrl.endsWith('/') ? '${baseUrl}chat/completions' : '$baseUrl/chat/completions';
      final uri = Uri.parse(url);
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 30);
      final request = await client.postUrl(uri);
      if (apiKey.isNotEmpty) request.headers.set('Authorization', 'Bearer $apiKey');
      request.headers.set('Content-Type', 'application/json');
      request.write(jsonEncode({
        'model': modelId,
        'messages': [{'role': 'user', 'content': 'Hi'}],
        'max_tokens': 10,
      }));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();
      if (response.statusCode == 200) {
        return null;
      } else {
        return 'HTTP ${response.statusCode}: ${body.length > 200 ? body.substring(0, 200) : body}';
      }
    } catch (e) {
      return '连接失败: ${e.toString()}';
    }
  }

  // 从 provider 获取模型列表
  Future<List<Map<String, dynamic>>> fetchModelsFromProvider(Map<String, dynamic> provider) async {
    final baseUrl = provider['baseUrl'] as String? ?? '';
    final apiKey = provider['apiKey'] as String? ?? '';
    if (baseUrl.isEmpty) throw Exception('Base URL 不能为空');

    // 尝试不同的 URL 模式
    final urlPatterns = <String>[];
    if (baseUrl.endsWith('/v1')) {
      urlPatterns.add('$baseUrl/models');
    } else if (baseUrl.endsWith('/v1/')) {
      urlPatterns.add('${baseUrl}models');
    } else if (baseUrl.endsWith('/')) {
      urlPatterns.add('${baseUrl}v1/models');
      urlPatterns.add('${baseUrl}models');
    } else {
      urlPatterns.add('$baseUrl/v1/models');
      urlPatterns.add('$baseUrl/models');
    }

    String? lastError;
    for (final url in urlPatterns) {
      try {
        final uri = Uri.parse(url);
        final client = HttpClient();
        client.connectionTimeout = const Duration(seconds: 15);
        final request = await client.getUrl(uri);
        if (apiKey.isNotEmpty) request.headers.set('Authorization', 'Bearer $apiKey');
        request.headers.set('Content-Type', 'application/json');
        final response = await request.close();
        final body = await response.transform(utf8.decoder).join();
        client.close();

        if (response.statusCode == 200) {
          final data = jsonDecode(body);
          final models = data['data'] as List? ?? [];
          return models.map((m) => {
            'id': m['id'] ?? '',
            'name': m['id'] ?? '',
            'input': ['text'],
          }).toList();
        } else {
          lastError = 'HTTP ${response.statusCode} at $url';
        }
      } catch (e) {
        lastError = 'URL $url 失败: ${e.toString()}';
      }
    }
    throw Exception(lastError ?? '所有 URL 均失败');
  }

  // 添加模型到 provider
  void addModelsToProvider(String providerId, List<Map<String, dynamic>> newModels) {
    _config?.addModelsToProvider(providerId, newModels);
    notifyListeners();
  }

  // 从 provider 移除模型
  void removeModelFromProvider(String providerId, String modelId) {
    _config?.removeModelFromProvider(providerId, modelId);
    notifyListeners();
  }

  // 更新 agent 默认模型
  void updateAgentModel(String agentId, String newModel) {
    _config?.updateAgentModel(agentId, newModel);
    notifyListeners();
  }

  // ========== Providers ==========
  List<Map<String, dynamic>> get providers => _config?.getProviderList() ?? [];

  void addProvider(String id, Map<String, dynamic> config) {
    _config?.addProvider(id, config);
    notifyListeners();
  }

  void updateProvider(String id, Map<String, dynamic> config) {
    _config?.updateProvider(id, config);
    notifyListeners();
  }

  void removeProvider(String id) {
    _config?.removeProvider(id);
    notifyListeners();
  }

  // ========== Channels ==========
  List<Map<String, dynamic>> get channels => _config?.getChannelList() ?? [];

  List<Map<String, dynamic>> get bindings => _config?.getBindings() ?? [];

  List<Map<String, dynamic>> getBindingsForChannel(String channelType) {
    return _config?.getBindingsForChannel(channelType) ?? [];
  }

  void removeChannel(String type) {
    _config?.removeChannel(type);
    notifyListeners();
  }

  // ========== Agents ==========
  List<Map<String, dynamic>> get agents => _config?.getAgentList() ?? [];
}
