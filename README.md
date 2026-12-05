# Editroom Relay

<p align="center"><img src="docs/relay-icon.png" width="128" alt="Editroom Relay ZXQ icon"></p>

一款面向 Mac 的视频编辑器，支持多轨剪辑、调色、音频混音和 AI 辅助剪辑。

**[下载 DMG](https://github.com/Elij-0402/Editroom/releases/latest/download/Editroom-Relay-macOS-arm64.dmg)** · [下载 ZIP](https://github.com/Elij-0402/Editroom/releases/latest/download/Editroom-Relay-macOS-arm64.zip) · [版本记录](https://github.com/Elij-0402/Editroom/releases)

支持 Apple silicon Mac，需 macOS 14 或更高版本。

![Editroom Relay 界面](docs/screenshot.webp)

## 功能

- **视频剪辑**：多轨时间线、分割、波纹删除、定格、倒放和变速曲线。
- **画面处理**：LUT 调色、曝光与白平衡调整、转场、文字叠加。
- **音频混音**：波形预览、音量调节、淡入淡出、响度标准化。
- **灵活导出**：支持横屏、竖屏、方形画幅和响度目标设置。
- **AI 辅助**：用自然语言描述剪辑需求，支持 Codex、Claude 和本机模型。

## 安装

1. 下载并打开 DMG，将 **Editroom Relay** 拖入 **Applications（应用程序）**。
2. 启动应用，导入素材并拖到时间线，即可开始剪辑。

安装包尚未通过 Apple 公证；首次打开如被系统拦截，可在 **系统设置 → 隐私与安全性** 中允许打开。

## AI 剪辑

### 使用 CC Switch

1. 安装独立的 Codex CLI，在 CC Switch 中配置并启用 Codex 服务商和模型。
2. 打开 **Magic → CC Switch**（位于 Local 后），确认服务商并选择模型。**Codex** 标签保留官方账号入口。
3. 输入剪辑需求，例如「剪成 30 秒竖屏短片，添加淡入淡出」。
4. 在 CC Switch 切换服务商后，点击服务商右侧的刷新图标，或重新打开 Magic。

此模式无需登录官方账号，API 用量由所选服务商计费。服务商需支持 Responses API 和工具调用；分析画面还需支持图片输入。

### 其他方式

- **Claude / Codex 官方账号**：按 Magic 中的提示连接相应客户端并登录。
- **Local 本机模型**：需 macOS 26 或更高版本，并启用 Apple Intelligence。

输入 `@` 引用素材，使用 `@playhead` 指定播放头位置。AI 剪辑操作可以撤销。

## 本地构建

需安装完整的 Xcode 26 或更高版本。在仓库目录运行：

```sh
swift test
python3 scripts/test-magic-ui.py
bash scripts/build-relay.sh
bash scripts/verify-relay.sh
```

DMG 和 ZIP 安装包输出到 `dist/`。

`main`、`Feture` 分支及 PR 会执行配置测试、原生界面验收、Release 构建和安装包校验。
CI 提供 `Editroom-Relay-acceptance`（日志与原生渲染图）和 `Editroom-Relay-macOS-arm64`（安装包）两个产物。
只有 `relay-v*` 标签或明确指定发布标签的手动任务才发布 Release。验收范围和复现步骤见 [验收说明](docs/magic-ui-acceptance.md)。

Release 同时提供构建来源、校验和及验收证据。维护者的合并、通知和回退步骤见 [发布与回滚](docs/release-operations.md)。

## 许可

本项目采用 [MIT 许可证](LICENSE)。

FFmpeg 采用 LGPL 2.1 或更高版本，详见 [许可与构建说明](Vendor/ffmpeg/README.md)。Sparkle、TOMLKit 和 toml++ 采用 MIT 许可证。
