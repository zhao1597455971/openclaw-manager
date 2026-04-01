import 'dart:io';
import 'dart:typed_data';
import 'package:dartssh2/dartssh2.dart';

class NasConnectionService {
  final String host;
  final int port;
  final String username;
  final String password;
  final String? privateKeyPath;

  SSHClient? _client;
  bool _isConnected = false;

  NasConnectionService({
    required this.host,
    this.port = 22,
    required this.username,
    required this.password,
    this.privateKeyPath,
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
      return true;
    } catch (e) {
      _isConnected = false;
      return false;
    }
  }

  Future<void> disconnect() async {
    _client?.close();
    _client = null;
    _isConnected = false;
  }

  Future<String?> downloadFile(String remotePath, String localPath) async {
    if (_client == null || !_isConnected) {
      throw Exception('未连接 NAS');
    }
    try {
      final sftp = await _client!.sftp();
      final file = await sftp.open(remotePath, mode: SftpFileOpenMode.read);
      final content = await file.read().join();
      await file.close();
      await File(localPath).writeAsString(content);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> uploadFile(String localPath, String remotePath) async {
    if (_client == null || !_isConnected) {
      throw Exception('未连接 NAS');
    }
    try {
      final sftp = await _client!.sftp();
      final file = await sftp.open(remotePath,
          mode: SftpFileOpenMode.create |
              SftpFileOpenMode.write |
              SftpFileOpenMode.truncate);
      final localFile = File(localPath);
      final content = await localFile.readAsBytes();
      await file.write(Stream.value(content));
      await file.close();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> readRemoteFile(String remotePath) async {
    if (_client == null || !_isConnected) {
      throw Exception('未连接 NAS');
    }
    try {
      final sftp = await _client!.sftp();
      final file = await sftp.open(remotePath, mode: SftpFileOpenMode.read);
      final content = await file.read().join();
      await file.close();
      return content;
    } catch (e) {
      return null;
    }
  }

  Future<String?> writeRemoteFile(String remotePath, String content) async {
    if (_client == null || !_isConnected) {
      throw Exception('未连接 NAS');
    }
    try {
      final sftp = await _client!.sftp();
      final file = await sftp.open(remotePath,
          mode: SftpFileOpenMode.create |
              SftpFileOpenMode.write |
              SftpFileOpenMode.truncate);
      await file.write(Stream.value(Uint8List.fromList(content.codeUnits)));
      await file.close();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<bool> fileExists(String remotePath) async {
    if (_client == null || !_isConnected) return false;
    try {
      final sftp = await _client!.sftp();
      await sftp.stat(remotePath);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<String?> executeCommand(String command) async {
    if (_client == null || !_isConnected) {
      throw Exception('未连接 NAS');
    }
    try {
      final result = await _client!.run(command);
      return String.fromCharCodes(result);
    } catch (e) {
      return e.toString();
    }
  }
}