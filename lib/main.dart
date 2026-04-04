import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/openclaw_provider.dart';
import 'screens/config_home_screen.dart';
import 'services/app_logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLogger().init();
  AppLogger().info('应用启动');
  runApp(const OpenClawManagerApp());
}

class OpenClawManagerApp extends StatelessWidget {
  const OpenClawManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => OpenClawProvider(),
      child: MaterialApp(
        title: 'OpenClaw 管理器',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6750A4),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6750A4),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const ConfigHomeScreen(),
      ),
    );
  }
}
