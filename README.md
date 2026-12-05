# ZXQ Cut

<p align="center"><img src="docs/brand/icon.png" width="128" alt="ZXQ Cut 交错剪辑轨道图标"></p>

**让每一帧，各得其位。**

面向 Apple silicon Mac 的视频编辑器，支持多轨剪辑与可撤销的 AI 辅助操作。基于 [Editroom](https://github.com/robbietilton/Editroom) 的 MIT 许可代码独立维护，上游核心贡献来自 Wonder Assembly LLC 及其贡献者。

ZXQ Cut 是原 Editroom Relay 的新品牌。1.3.0 / build 32 的发布说明见[候选版本说明](docs/releases/zxq-cut-v1.3.0-1.md)；安装包尚待发布，不能把此前 Relay 的 Release 当作 ZXQ Cut 安装包。[版本页面](https://github.com/Elij-0402/ZXQ-Cut/releases)

支持 macOS 14 或更高版本。Local 模型还要求支持 Apple Intelligence 的系统和设备。

![ZXQ Cut 实际界面，素材为本项目程序生成的 Time Study](docs/brand/editor.png)

## 编辑与 AI

- **剪辑基础**：继承上游的多轨时间线、分割、波纹删除、变速、调色、文字、转场与音频混音。
- **CC Switch 入口**：读取当前 Codex 服务商配置，提供独立入口、模型与推理强度选择、服务商刷新及错误提示。
- **连接方式可选**：Claude、Codex 官方账号、Local 与 CC Switch 四个入口；官方与自定义服务商分别保存模型偏好。
- **独立的外部连接**：使用 `zxq_cut` MCP 身份，与上游 `editroom` 连接并存；自动连接/断开只管理本应用创建的配置区块。
- **可核查的分发**：应用内置完整离线许可；Release 同时提供 FFmpeg 对应源码、构建记录、校验和及验收证据。

上述基础剪辑功能来自开源上游。新增集成与发布改动见 [NOTICE](NOTICE.md)，不把继承功能表述为全部原创。

## 安装与升级

发布后下载名称以 `ZXQ-Cut-macOS-arm64` 开头的 DMG 或 ZIP。打开 DMG，将 **ZXQ Cut.app** 拖入 Applications。当前构建为 ad-hoc 签名，尚未完成 Apple Developer ID 签名及公证；首次启动可能需要在系统的隐私与安全性设置中确认。

从 Relay 升级前先保存项目并退出旧应用。新旧应用共享原有 Bundle ID 和数据目录；安装新应用后，把 Applications 中的旧 Relay 应用移到备份位置，避免同时启动两份应用。不要删除 `~/Library/Application Support/Editroom Relay`。

`.room` 与旧 `.cutplay` 项目格式继续支持。外部 AI 客户端需要重新连接 **ZXQ Cut**；应用不会改写或删除旧 `editroom` 条目。若旧条目指向 Relay，可在确认路径和备份配置后手动移除；若指向上游 Editroom，应保留。详见[发布与迁移](docs/release-operations.md)。

## 使用 CC Switch

1. 安装独立 Codex CLI，在 CC Switch 中配置并启用支持 Responses API 和工具调用的服务商。
2. 打开 **Magic → CC Switch**，核对服务商、模型和推理强度。
3. 输入剪辑需求；用 `@` 引用素材，或用 `@playhead` 指定播放头。服务商切换后点击刷新。

此模式使用所选服务商的认证与计费；不要求官方账号。画面分析还需要服务商支持图片输入。真实服务商可用性需要单独验证，本仓库的自动验收不发送付费请求。

## 本地构建

安装完整 Xcode 26 或更高版本，在仓库目录运行：

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test
python3 -m unittest discover -s Tests/ReleaseTools -v
python3 scripts/test-magic-ui.py
bash scripts/build-relay.sh
bash scripts/verify-relay.sh
python3 scripts/archive-acceptance.py
```

产物在 `dist/`。脚本名称中的 `relay` 是保留的构建入口；输出名称均为 ZXQ Cut。`main`、`Feture` 和 PR 执行测试与构建；只有受限的 `zxq-cut-v*` 标签或手动发布任务会运行发布器。未提交的构建会被发布器拒绝。

[验收范围](docs/magic-ui-acceptance.md) · [发布与回滚](docs/release-operations.md) · [素材来源](docs/asset-provenance.md) · [发布前处理报告](docs/audits/2026-12-05-implementation.md)

## 许可与来源

保留原 [MIT LICENSE](LICENSE)：Copyright (c) 2026 Wonder Assembly LLC。新增代码和本项目生成的品牌素材按相同 MIT 条款提供；这不授予第三方商标权，也不表示第三方认可。

完整许可见 [Licenses](Licenses/) 与 [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES.md)，也可从应用 **About ZXQ Cut → Licenses and credits** 离线查看。FFmpeg 作为独立程序采用 LGPL 2.1 或更高版本；[对应源码与构建说明](Vendor/ffmpeg/README.md)随 Release 提供。作者及贡献者历史保留在 Git 中。
