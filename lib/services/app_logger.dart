import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLogger {
  static final AppLogger _instance = AppLogger._internal();
  factory AppLogger() => _instance;
  AppLogger._internal();
  
  String? _logFilePath;
  bool _enabled = true;
  
  bool get enabled => _enabled;
  
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool('log_enabled') ?? true;
    
    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    _logFilePath = '${dir.path}/openclaw_manager_$timestamp.log';
  }
  
  Future<void> toggleEnabled() async {
    _enabled = !_enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('log_enabled', _enabled);
  }
  
  Future<void> log(String level, String message, [Object? error, StackTrace? stackTrace]) async {
    if (!_enabled || _logFilePath == null) return;
    
    final timestamp = DateTime.now().toIso8601String();
    final buffer = StringBuffer();
    buffer.writeln('[$timestamp] [$level] $message');
    
    if (error != null) {
      buffer.writeln('  Error: $error');
    }
    if (stackTrace != null) {
      buffer.writeln('  StackTrace: $stackTrace');
    }
    
    try {
      final file = File(_logFilePath!);
      await file.writeAsString(buffer.toString(), mode: FileMode.append);
    } catch (e) {
      // 静默失败
    }
  }
  
  void info(String message) => log('INFO', message);
  void warning(String message) => log('WARNING', message);
  void error(String message, [Object? error, StackTrace? stackTrace]) => log('ERROR', message, error, stackTrace);
  void debug(String message) => log('DEBUG', message);
}
