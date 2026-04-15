# OpenClaw Manager

> OpenClaw 配置文件可视化管理工具 + SSH 远程管理

[![Flutter](https://img.shields.io/badge/Flutter-3.41-blue.svg)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows-lightgrey.svg)]()
[![Made with AI](https://img.shields.io/badge/Made%20with-AI-purple.svg)]()

---

## 项目灵感

在使用 OpenClaw 的过程中，我发现市面上现有的可视化管理工具普遍存在**过于复杂、功能冗杂**的问题。在 Docker 环境下部署这些工具更是繁琐，对于只想简单管理配置文件的用户来说门槛太高。

于是我想：**能不能做一个轻量化的配置文件管理工具？** 只需要几个常用功能，无需部署，双击即用。

这个项目完全由 AI 搭建实现，包括代码编写、README 撰写以及 GitHub 仓库上传，希望能为 OpenClaw 社区提供一个简洁实用的选择。

---

## 痛点

OpenClaw 的配置文件 `openclaw.json` 是一个复杂的 JSON 结构，包含了 API 渠道、消息渠道、智能体、网关设置等多个模块。手动编辑这个文件存在以下问题：

- **格式易错**：JSON 手动编辑容易出现格式错误，导致 OpenClaw 无法启动
- **效率低下**：添加/删除 API 渠道需要手动编辑多处配置
- **测试困难**：无法快速测试 API 渠道的连通性
- **管理复杂**：多渠道、多智能体的配置关系难以维护
- **无备份机制**：直接修改原始文件风险较大

## 解决方案

OpenClaw Manager 提供了一个直观的图形界面来管理 OpenClaw 配置文件：

### 核心功能

| 功能模块 | 说明 |
|---------|------|
| **API 渠道管理** | 添加、编辑、删除 API 渠道（OpenAI、Anthropic 等） |
| **模型管理** | 从 API 自动获取可用模型，批量添加到配置 |
| **连接测试** | 测试单个 API 渠道或模型的连通性 |
| **消息渠道** | 查看 Telegram、微信等消息渠道配置及绑定关系 |
| **智能体管理** | 管理 `agents.defaults.model`、`agents.defaults.models` 及单个 Agent 的模型覆盖 |
| **自动备份** | 每次保存前自动创建带时间戳的备份文件 |
| **路径记忆** | 自动记住上次打开的配置文件路径 |
| **SSH 远程管理** | 通过 SSH 连接 NAS，远程执行 OpenClaw 命令 |

### SSH 远程管理

通过 SSH 连接到你的 NAS 服务器，远程执行 OpenClaw CLI 命令：

| 命令 | 说明 |
|------|------|
| 重启 Gateway | `docker restart openclaw` |
| 查看日志 | `openclaw logs --limit 100` |
| 健康检查 | `openclaw gateway health` |
| 版本信息 | `openclaw --version` |
| 服务状态 | `openclaw status` |
| 渠道列表 | `openclaw channels list` |

## 安装

### 方式一：安装包

下载最新版本的安装包：[Releases](https://github.com/zhao1597455971/openclaw-manager/releases)

运行 `OpenClaw管理器_1.1.0_Setup.exe` 安装即可。

### 方式二：从源码构建

```bash
# 克隆仓库
git clone https://github.com/zhao1597455971/openclaw-manager.git
cd openclaw-manager

# 安装依赖
flutter pub get

# 构建 Windows 版本
flutter build windows --release
```

## 使用方法

### 1. 选择配置文件

启动程序后，点击「选择配置文件」按钮，选择你的 `openclaw.json` 文件。

如果你的 OpenClaw 部署在 NAS 上，确保 NAS 已映射为本地网络驱动器。

### 2. 管理 API 渠道

- **添加渠道**：点击「添加渠道」，填写 Base URL、API Key 等信息
- **获取模型**：点击渠道右侧的「获取模型」按钮，自动从 API 获取可用模型列表
- **测试连接**：点击模型右侧的播放按钮测试单个模型

### 3. 管理消息渠道

查看 Telegram、微信等消息渠道的配置，包括：
- Bot Token
- 子账号配置
- 绑定的 Agents

### 4. 管理 Agents

查看所有智能体列表，管理全局默认模型、`agents.defaults.models` 模型目录，以及单个 Agent 的模型覆盖关系。

### 5. 保存配置

点击左侧「保存配置」按钮，程序会：
1. 自动创建备份文件（格式：`openclaw.json.bak.2024-04-01T12-00-00`）
2. 保存新的配置文件

### 6. SSH 远程管理

首次使用时会引导你设置 SSH 连接：
1. 输入 NAS 的 IP 地址、端口（默认 22）
2. 输入用户名和密码
3. 输入 OpenClaw 容器名称（默认 openclaw）
4. 连接成功后即可远程执行命令

## 支持的配置项

### API 渠道

- OpenAI
- Anthropic
- DeepSeek
- 阿里通义
- Moonshot
- Ollama
- Google
- Azure
- 自定义渠道

### 消息渠道

- Telegram
- Discord
- 微信（通过 openclaw-weixin 插件）
- WhatsApp
- Slack
- Matrix

## 技术栈

- **Flutter 3.41** - 跨平台 UI 框架
- **Provider** - 状态管理
- **SharedPreferences** - 本地配置存储
- **File Picker** - 文件选择
- **dartssh2** - SSH 连接

## 项目结构

```
lib/
├── main.dart                    # 应用入口
├── models/
│   └── openclaw_config.dart     # 配置文件模型
├── providers/
│   └── openclaw_provider.dart   # 状态管理
├── screens/
│   ├── config_home_screen.dart  # 主界面
│   └── ssh_commands_screen.dart # SSH 命令界面
├── services/
│   ├── nas_ssh_service.dart     # SSH 服务
│   └── app_logger.dart          # 日志服务
└── widgets/
    ├── provider_card.dart       # API 渠道卡片
    ├── provider_dialog.dart     # 渠道编辑对话框
    ├── channel_card.dart        # 消息渠道卡片
    ├── fetch_models_dialog.dart # 获取模型对话框
    └── ssh_connection_dialog.dart # SSH 连接对话框
```

## 贡献

欢迎提交 Issue 和 Pull Request！

## License

MIT License

## 致谢

- [OpenClaw](https://github.com/openclaw/openclaw) - 优秀的 AI Agent 平台
- [Flutter](https://flutter.dev) - 跨平台 UI 框架
- [dartssh2](https://pub.dev/packages/dartssh2) - Dart SSH2 客户端
