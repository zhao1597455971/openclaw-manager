import 'package:flutter/material.dart';

class NasConnectionDialog extends StatefulWidget {
  final Function(String host, int port, String username, String password, String remotePath) onConnect;

  const NasConnectionDialog({super.key, required this.onConnect});

  @override
  State<NasConnectionDialog> createState() => _NasConnectionDialogState();
}

class _NasConnectionDialogState extends State<NasConnectionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _hostController = TextEditingController();
  final _portController = TextEditingController(text: '22');
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _pathController = TextEditingController(text: '/volume1/openclaw/openclaw.json');

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.cloud_outlined),
          SizedBox(width: 8),
          Text('连接 NAS'),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _hostController,
                  decoration: const InputDecoration(
                    labelText: 'NAS IP/域名',
                    hintText: '192.168.1.100',
                    prefixIcon: Icon(Icons.dns),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入 NAS 地址';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _portController,
                  decoration: const InputDecoration(
                    labelText: '端口',
                    hintText: '22',
                    prefixIcon: Icon(Icons.numbers),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: '用户名',
                    hintText: 'admin',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入用户名';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: '密码',
                    prefixIcon: Icon(Icons.lock),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入密码';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _pathController,
                  decoration: const InputDecoration(
                    labelText: '配置文件路径',
                    hintText: '/volume1/openclaw/openclaw.json',
                    prefixIcon: Icon(Icons.folder),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入配置文件路径';
                    }
                    return null;
                  },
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
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onConnect(
                _hostController.text,
                int.tryParse(_portController.text) ?? 22,
                _usernameController.text,
                _passwordController.text,
                _pathController.text,
              );
              Navigator.pop(context);
            }
          },
          child: const Text('连接'),
        ),
      ],
    );
  }
}
