import 'package:flutter/material.dart';

class SshConnectionDialog extends StatefulWidget {
  final Function(String host, int port, String username, String password, String containerName) onConnect;
  final bool isFirstTime;

  const SshConnectionDialog({
    super.key, 
    required this.onConnect,
    this.isFirstTime = false,
  });

  @override
  State<SshConnectionDialog> createState() => _SshConnectionDialogState();
}

class _SshConnectionDialogState extends State<SshConnectionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _hostController = TextEditingController();
  final _portController = TextEditingController(text: '22');
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _containerController = TextEditingController(text: 'openclaw');

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _containerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.terminal, size: 24),
          const SizedBox(width: 8),
          Text(widget.isFirstTime ? '首次设置 - 连接 NAS' : '连接 NAS 服务器'),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.isFirstTime)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, size: 18, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 8),
                            Text('连接说明', style: TextStyle(fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.primary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '本应用将 SSH 连接到你的 NAS 服务器，通过 sudo -i 进入 root 用户，然后执行 Docker 命令来管理 OpenClaw。',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                TextFormField(
                  controller: _hostController,
                  decoration: const InputDecoration(
                    labelText: 'NAS IP / 域名',
                    hintText: '例如: 192.168.1.100',
                    prefixIcon: Icon(Icons.computer),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入 NAS 地址';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _portController,
                  decoration: const InputDecoration(
                    labelText: 'SSH 端口',
                    hintText: '默认: 22',
                    prefixIcon: Icon(Icons.numbers),
                    helperText: '一般 NAS 默认是 22，不需要修改',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'SSH 用户名',
                    hintText: '例如: admin',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入用户名';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'SSH 密码',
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
                const SizedBox(height: 12),
                TextFormField(
                  controller: _containerController,
                  decoration: const InputDecoration(
                    labelText: 'OpenClaw 容器名称',
                    hintText: '例如: openclaw',
                    prefixIcon: Icon(Icons.view_in_ar),
                    helperText: '如果不确定，请保持默认 openclaw',
                  ),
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
                _containerController.text,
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
