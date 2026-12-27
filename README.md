# 深蓝日志（deepal-log）

本仓库基于 [flutter-template](https://github.com/huangbh1024/flutter-template)
创建：feature-first 分层、Riverpod 状态管理、Material 3 主题 token，
Android / iOS 双端 CI 打包，以及面向 AI 代理的协作规范。

## 项目标识

| 项 | 值 |
| --- | --- |
| Dart 包名 | `deepal_log` |
| Bundle ID | `com.deepal.log` |
| 显示名 | 深蓝日志 |
| 后端接口 | `http://114.132.222.155:18080`（deepal-log-api，`--dart-define=API_BASE_URL` 可覆盖） |

## 快速开始

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```

## 目录结构

```text
.
├── CLAUDE.md                  # AI / 自动化代理规范（最高约束）
├── AGENTS.md                  # 代理规范速查
├── CONTRIBUTING.md            # 分支、CI、签名、开发流程
├── docs/
│   ├── architecture.md        # 分层、数据流、主题、测试约定
│   ├── CI.md                  # Android / iOS CI 与签名说明
│   ├── DEBUG.md               # 真机调试面板（ISpect）使用说明
│   └── api-contract.md        # 后端接口契约与客户端接入现状
├── .github/
│   ├── actions/setup-flutter/ # 工作流共用：安装 Flutter + 缓存
│   ├── workflows/
│   │   ├── flutter-android.yml    # PR verify + main 构建 APK
│   │   ├── flutter-ios.yml        # main / 手动构建 IPA
│   │   ├── flutter-debug-apk.yml  # debug/** 或手动：带调试面板的 profile APK
│   │   └── release.yml            # tag 发布签名包 + GitHub Release
│   └── dependabot.yml         # actions / pub 依赖周更
├── .editorconfig              # 编辑器基础设置
├── .gitattributes             # 统一 LF
├── .metadata                  # Flutter 项目元数据
├── lib/                       # 分层脚手架 + energy / sample feature
├── test/                      # 单测与 widget 测试示例
├── android/                   # 已接入 release 签名配置
├── ios/                       # Runner 工程（未签名，CI 支持签名导入）
├── .vscode/launch.json        # 调试配置（debug / profile 默认开调试面板）
└── tool/
    ├── rename_project.sh      # 一键改包名 / 显示名
    └── run_debug.sh           # 开发启动脚本（默认开调试面板）
```

## CI 行为

| 事件 | 结果 |
| --- | --- |
| PR → `main` | `verify`：`pub get` + `format` 检查 + `analyze` + `test`，不打包 |
| PR 合并进 `main` | 构建 Android APK（arm64）与 iOS IPA，上传 Artifact |
| 推送 `v*` tag | 构建签名 APK / IPA 并创建 GitHub Release |
| 只改文档的合并 | 不触发构建 |
| 推送 `debug/**` 分支 / Debug APK 工作流 | 构建带调试面板的 profile APK（Artifact） |
| Actions → Run workflow | 手动出 Android / iOS 包 |

## 开发约定（摘要）

- 不直接 push `main`，一律 `feat/*`、`fix/*` … 分支 + PR；
- 页面只通过 provider 取数，仓库接口与 Mock 实现分离；
- 金额用整数分，日期展示统一走 `core/format`；
- 颜色 / 间距从 `context.palette` / `context.tokens` 取；
- 提交前 `dart format` 无 diff、`flutter analyze` 零 issue、`flutter test` 全绿；
- 真机调试面板：用 `./tool/run_debug.sh` 或 VS Code 的 debug 配置启动会默认开启；
  release 构建自动关闭，详见 [docs/DEBUG.md](docs/DEBUG.md)。

完整规则见 [CLAUDE.md](CLAUDE.md)，架构说明见
[docs/architecture.md](docs/architecture.md)。

## 后续待办

- 初始化仓库并建立分支保护：`git init`、首次提交后推送到远端，保护 `main`
  并要求 `verify` 检查通过（见 [CONTRIBUTING.md](CONTRIBUTING.md)）；
- 配置签名 secrets（可选，详见 [docs/CI.md](docs/CI.md)）：
  - Android：`ANDROID_KEYSTORE_BASE64`、`ANDROID_KEYSTORE_PASSWORD`、
    `ANDROID_KEY_ALIAS`、`ANDROID_KEY_PASSWORD`
  - iOS：`IOS_CERTIFICATE_BASE64`、`IOS_CERTIFICATE_PASSWORD`、
    `IOS_PROVISIONING_PROFILE_BASE64`、`IOS_TEAM_ID`，Variable
    `IOS_EXPORT_METHOD`
- 按需替换应用图标、启动图，并把 `lib/features/sample` 示例 feature 换成业务模块。
