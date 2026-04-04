import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dartssh2/dartssh2.dart';
import 'app_logger.dart';

class NasSshService {
  final String host;
  final int port;
  final String username;
  final String password;

  SSHClient? _client;
  bool _isConnected = false;

  NasSshService({
    required this.host,
    this.port = 22,
    required this.username,
    required this.password,
  });

  bool get isConnected => _isConnected;

  Future<bool> connect() async {
    try {
      final socket = await SSHSocket.connect(host, port);
      _client = SSHClient(
        socket,
        username: username,
        onPasswordRequest: () => password,
      );
      _isConnected = true;
      AppLogger().info('SSH 连接成功: $host:$port, 用户: $username');
      return true;
    } catch (e) {
      AppLogger().error('SSH 连接失败: $host:$port', e);
      _isConnected = false;
      return false;
    }
  }

  Future<void> disconnect() async {
    _client?.close();
    _client = null;
    _isConnected = false;
  }

  Future<String?> execute(String command) async {
    if (_client == null || !_isConnected) {
      throw Exception('未连接 SSH');
    }
    try {
      final result = await _client!.run(command);
      return String.fromCharCodes(result);
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  Future<String?> executeWithSudo(String command) async {
    if (_client == null || !_isConnected) {
      AppLogger().warning('executeWithSudo: 未连接 SSH');
      throw Exception('未连接 SSH');
    }
    
    try {
      AppLogger().info('执行命令: $command');
      
      final fullCmd = 'echo "$password" | sudo -S -i bash -c "$command 2>&1"';
      
      final result = await _client!.run(fullCmd);
      var output = String.fromCharCodes(result);
      
      // 过滤掉无用输出
      final lines = output.split('\n');
      final filteredLines = lines.where((line) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) return false;
        if (trimmed.contains('Could not chdir to home directory')) return false;
        if (trimmed == 'Password:') return false;
        if (trimmed == 'Password') return false;
        return true;
      }).toList();
      
      output = filteredLines.join('\n');
      
      AppLogger().info('输出: ${output.length} 字符');
      
      return output.isNotEmpty ? output : '命令执行完成（无输出）';
    } catch (e) {
      AppLogger().error('executeWithSudo 失败', e);
      return 'Error: ${e.toString()}';
    }
  }

  // 执行 Docker 命令
  Future<String?> dockerExec(String openclawContainer, String command) async {
    return executeWithSudo('docker exec $openclawContainer $command');
  }

  // 重启 Gateway
  Future<String?> restartGateway({String containerName = 'openclaw'}) async {
    return executeWithSudo('docker restart $containerName');
  }

  // 查看日志
  Future<String?> viewLogs({String containerName = 'openclaw', int lines = 100}) async {
    return dockerExec(containerName, 'openclaw logs --limit $lines');
  }

  // 查看状态
  Future<String?> status({String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw status');
  }

  // 查看版本
  Future<String?> version({String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw --version');
  }

  // 健康检查
  Future<String?> health({String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw gateway health');
  }

  // 重启 Agent
  Future<String?> restartAgent(String agentId, {String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw agents restart $agentId');
  }

  // 查看已配置的渠道
  Future<String?> listChannels({String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw channels list');
  }

  // 渠道状态
  Future<String?> channelsStatus({String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw channels status');
  }

  // 运行 doctor 检查
  Future<String?> doctor({String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw doctor');
  }

  // 查看 cron 任务
  Future<String?> listCron({String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw cron list');
  }

  // 测试 API
  Future<String?> testApi(String provider, {String containerName = 'openclaw'}) async {
    return dockerExec(containerName, 'openclaw api test $provider');
  }

  // 获取容器列表
  Future<List<String>> listContainers() async {
    final result = await execute('docker ps --format "{{.Names}}"');
    if (result == null) return [];
    return result.trim().split('\n').where((c) => c.isNotEmpty).toList();
  }
}
