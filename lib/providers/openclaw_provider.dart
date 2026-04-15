import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/openclaw_config.dart';
import '../services/nas_ssh_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OpenClawProvider extends ChangeNotifier {
  OpenClawConfig? _config;
  bool _isLoading = false;
  String? _error;
  String? _selectedFilePath;
  NasSshService? _sshService;
  bool _isSshConnected = false;
  String _containerName = 'openclaw';
  bool _hasSshSetup = false;

  OpenClawConfig? get config => _config;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedFilePath => _selectedFilePath;
  bool get hasConfig => _config != null;
  bool get isSshConnected => _isSshConnected;
  String get containerName => _containerName;
  bool get hasSshSetup => _hasSshSetup;
  NasSshService? get sshService => _sshService;
  String get sshHost => _sshService?.host ?? '';
  int get sshPort => _sshService?.port ?? 22;

  static const _lastFileKey = 'last_config_file';
  static const _sshHostKey = 'ssh_host';
  static const _sshPortKey = 'ssh_port';
  static const _sshUserKey = 'ssh_username';
  static const _sshPassKey = 'ssh_password';
  static const _sshContainerKey = 'ssh_container';
  static const _sshSetupKey = 'ssh_setup_done';

  // 初始化时加载配置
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
      // 检查 SSH 是否已设置过
      _hasSshSetup = prefs.getBool(_sshSetupKey) ?? false;
      if (_hasSshSetup) {
        final savedHost = prefs.getString(_sshHostKey);
        final savedPort = prefs.getInt(_sshPortKey);
        final savedUser = prefs.getString(_sshUserKey);
        final savedPass = prefs.getString(_sshPassKey);
        final savedContainer = prefs.getString(_sshContainerKey);

        if (savedHost != null && savedUser != null && savedPass != null) {
          _containerName = savedContainer ?? 'openclaw';
          // 自动连接
          await connectSsh(
            savedHost,
            savedPort ?? 22,
            savedUser,
            savedPass,
            _containerName,
          );
        }
      }
    } catch (e) {
      // 静默失败
    }
    notifyListeners();
  }

  Future<void> loadConfig(String path) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final file = File(path);
      if (!await file.exists()) {
        throw Exception('配置文件不存在: $path');
      }
      final content = await file.readAsString();
      final jsonData = json.decode(content) as Map<String, dynamic>;
      _config = OpenClawConfig(config: jsonData, filePath: path);
      _selectedFilePath = path;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastFileKey, path);
      _error = null;
    } catch (e) {
      _error = '加载配置失败: ${e.toString()}';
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

  // ========== SSH 连接 ==========
  Future<void> connectSsh(
    String host,
    int port,
    String username,
    String password,
    String containerName,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _sshService = NasSshService(
        host: host,
        port: port,
        username: username,
        password: password,
      );
      final connected = await _sshService!.connect();

      if (!connected) {
        throw Exception('无法连接到 SSH 服务器');
      }

      _containerName = containerName;
      _isSshConnected = true;
      _hasSshSetup = true;

      // 保存连接信息
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sshHostKey, host);
      await prefs.setInt(_sshPortKey, port);
      await prefs.setString(_sshUserKey, username);
      await prefs.setString(_sshPassKey, password);
      await prefs.setString(_sshContainerKey, containerName);
      await prefs.setBool(_sshSetupKey, true);

      _error = null;
    } catch (e) {
      _error = 'SSH 连接失败: ${e.toString()}';
      _sshService = null;
      _isSshConnected = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> disconnectSsh() async {
    await _sshService?.disconnect();
    _sshService = null;
    _isSshConnected = false;
    notifyListeners();
  }

  Future<void> clearSshSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sshHostKey);
    await prefs.remove(_sshPortKey);
    await prefs.remove(_sshUserKey);
    await prefs.remove(_sshPassKey);
    await prefs.remove(_sshContainerKey);
    await prefs.setBool(_sshSetupKey, false);
    _hasSshSetup = false;
    await disconnectSsh();
    notifyListeners();
  }

  // ========== OpenClaw Docker 命令 ==========
  Future<String?> restartGateway() async {
    if (!_isSshConnected || _sshService == null) return '未连接 SSH';
    return _sshService!.restartGateway(containerName: _containerName);
  }

  Future<String?> viewLogs({int lines = 100}) async {
    if (!_isSshConnected || _sshService == null) return '未连接 SSH';
    return _sshService!.viewLogs(containerName: _containerName, lines: lines);
  }

  Future<String?> status() async {
    if (!_isSshConnected || _sshService == null) return '未连接 SSH';
    return _sshService!.status(containerName: _containerName);
  }

  Future<String?> version() async {
    if (!_isSshConnected || _sshService == null) return '未连接 SSH';
    return _sshService!.version(containerName: _containerName);
  }

  Future<String?> health() async {
    if (!_isSshConnected || _sshService == null) return '未连接 SSH';
    return _sshService!.health(containerName: _containerName);
  }

  Future<String?> restartAgent(String agentId) async {
    if (!_isSshConnected || _sshService == null) return '未连接 SSH';
    return _sshService!.restartAgent(agentId, containerName: _containerName);
  }

  Future<String?> listChannels() async {
    if (!_isSshConnected || _sshService == null) return '未连接 SSH';
    return _sshService!.listChannels(containerName: _containerName);
  }

  Future<String?> testApi(String provider) async {
    if (!_isSshConnected || _sshService == null) return '未连接 SSH';
    return _sshService!.testApi(provider, containerName: _containerName);
  }

  Future<List<String>> listContainers() async {
    if (!_isSshConnected || _sshService == null) return [];
    return _sshService!.listContainers();
  }

  // ========== 测试 API ==========
  Future<String?> testProviderConnection(Map<String, dynamic> provider) async {
    final baseUrl = provider['baseUrl'] as String? ?? '';
    final apiKey = provider['apiKey'] as String? ?? '';
    if (baseUrl.isEmpty) {
      return 'Base URL 不能为空';
    }
    try {
      final url = baseUrl.endsWith('/')
          ? '${baseUrl}v1/models'
          : '$baseUrl/v1/models';
      final uri = Uri.parse(url);
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 10);
      final request = await client.getUrl(uri);
      if (apiKey.isNotEmpty) {
        request.headers.set('Authorization', 'Bearer $apiKey');
      }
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

  Future<String?> testModel(
    Map<String, dynamic> provider,
    String modelId,
  ) async {
    final baseUrl = provider['baseUrl'] as String? ?? '';
    final apiKey = provider['apiKey'] as String? ?? '';
    if (baseUrl.isEmpty) {
      return 'Base URL 不能为空';
    }
    try {
      final url = baseUrl.endsWith('/')
          ? '${baseUrl}chat/completions'
          : '$baseUrl/chat/completions';
      final uri = Uri.parse(url);
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 30);
      final request = await client.postUrl(uri);
      if (apiKey.isNotEmpty) {
        request.headers.set('Authorization', 'Bearer $apiKey');
      }
      request.headers.set('Content-Type', 'application/json');
      request.write(
        jsonEncode({
          'model': modelId,
          'messages': [
            {'role': 'user', 'content': 'Hi'},
          ],
          'max_tokens': 10,
        }),
      );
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

  Future<List<Map<String, dynamic>>> fetchModelsFromProvider(
    Map<String, dynamic> provider,
  ) async {
    final baseUrl = provider['baseUrl'] as String? ?? '';
    final apiKey = provider['apiKey'] as String? ?? '';
    if (baseUrl.isEmpty) {
      throw Exception('Base URL 不能为空');
    }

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
        if (apiKey.isNotEmpty) {
          request.headers.set('Authorization', 'Bearer $apiKey');
        }
        request.headers.set('Content-Type', 'application/json');
        final response = await request.close();
        final body = await response.transform(utf8.decoder).join();
        client.close();
        if (response.statusCode == 200) {
          final data = jsonDecode(body);
          final models = data['data'] as List? ?? [];
          return models
              .map(
                (m) => {
                  'id': m['id'] ?? '',
                  'name': m['id'] ?? '',
                  'input': ['text'],
                },
              )
              .toList();
        } else {
          lastError = 'HTTP ${response.statusCode} at $url';
        }
      } catch (e) {
        lastError = 'URL $url 失败: ${e.toString()}';
      }
    }
    throw Exception(lastError ?? '所有 URL 均失败');
  }

  void addModelsToProvider(
    String providerId,
    List<Map<String, dynamic>> newModels,
  ) {
    _config?.addModelsToProvider(providerId, newModels);
    notifyListeners();
  }

  void removeModelFromProvider(String providerId, String modelId) {
    _config?.removeModelFromProvider(providerId, modelId);
    notifyListeners();
  }

  void updateAgentModel(String agentId, String newModel) {
    _config?.updateAgentModel(agentId, newModel);
    notifyListeners();
  }

  void clearAgentModelOverride(String agentId) {
    _config?.clearAgentModelOverride(agentId);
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

  void removeChannel(String type) {
    _config?.removeChannel(type);
    notifyListeners();
  }

  List<Map<String, dynamic>> get bindings => _config?.getBindings() ?? [];

  List<Map<String, dynamic>> getBindingsForChannel(String channelType) {
    return _config?.getBindingsForChannel(channelType) ?? [];
  }

  // ========== Agents ==========
  List<Map<String, dynamic>> get agents => _config?.getAgentList() ?? [];

  Map<String, dynamic> get agentDefaultModels =>
      _config?.getAgentDefaultModels() ?? {};

  List<String> get agentAllowedModelIds {
    final keys = agentDefaultModels.keys
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    keys.sort();
    return keys;
  }

  String get agentsDefaultPrimaryModel =>
      _config?.getAgentsDefaultPrimaryModel() ?? '';

  String getAgentPrimaryModel(String agentId) =>
      _config?.getAgentPrimaryModel(agentId) ?? '';

  void updateAgentsDefaultPrimaryModel(String newModel) {
    _config?.updateAgentsDefaultPrimaryModel(newModel);
    notifyListeners();
  }

  void clearAgentsDefaultPrimaryModel() {
    _config?.clearAgentsDefaultPrimaryModel();
    notifyListeners();
  }

  void replaceAgentDefaultModels(Map<String, dynamic> models) {
    _config?.replaceAgentDefaultModels(models);
    notifyListeners();
  }
}
