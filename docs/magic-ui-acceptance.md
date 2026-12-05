# ZXQ Cut 原生与分发验收

## 范围

保留 Claude、Codex、Local、CC Switch 四个入口和既有偏好键。Codex 与 CC Switch 共用原有执行后端，通过 `useCodexConfiguration` 切换。新增独立 MCP 身份与安全配置编辑；所有测试在隔离配置中运行。

## 复现

在安装完整 Xcode 的 Apple silicon Mac 上：

```sh
swift test
python3 -m unittest discover -s Tests/ReleaseTools -v
python3 scripts/test-magic-ui.py
bash scripts/build-relay.sh
bash scripts/verify-relay.sh
python3 scripts/archive-acceptance.py
```

默认 Xcode 指向 Command Line Tools 时，可设置 `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`。构建脚本在这个常见路径存在时自动选用完整 Xcode。

- 配置单元测试：服务商读取、隔离执行配置、错误脱敏、凭据检查、上游 MCP 保留、手工或歧义区块拒绝修改。
- 原生集成：真实连接/断开、Claude 扩展 manifest、MCP 握手、离线许可证、Base.mp4；四入口状态、偏好恢复、长文本和错误配置。
- 引擎冒烟：导入程序生成的媒体，保存项目，重开 `.room` 与 `.cutplay`，加载底片，导出并解码 0.5 秒 H.264 视频。它不代表全引擎自测通过。
- 原生渲染：真实编辑界面及 11 种 Magic 场景，包括四种主题、长服务商名称、无推理强度、错误配置和长提示词。
- 分发验证：Release 构建、ad-hoc 签名、arm64、品牌身份；只读挂载 DMG，对比 ZIP 应用内容；核验完整许可、FFmpeg 对应源码和签名以外的二进制内容、底片、App/安装卷图标。
- 发布拒绝：错仓库、错标签、未合并提交、脏构建、缺少许可/源码、错误校验和；已公开版本不可被覆盖。

UI 脚本将源码复制至 `build/magic-ui-acceptance/source`，在副本中注入入口；不替换业务类。使用独立 bundle ID、临时配置、拒绝执行的 CLI 夹具，不发送真实 AI 请求。示例媒体由 `make-brand.swift --demo-only` 创建。

结果为 `build/acceptance/magic-ui/results.json`，产品源码哈希为 `source-manifest.json`；渲染 PNG 和构建日志位于同一目录。项目/导出夹具不进入公开验收附件。

## CI 与人工检查

`Build ZXQ Cut` 在 main、Feture、PR 和手动任务中运行。失败也上传已有证据，构建成功后上传 `ZXQ-Cut-macOS-arm64`。普通分支和 PR 不创建 Release；发布要求 `zxq-cut-v*` 标签、main 中的提交以及完整附件。

人工检查仍包括 Finder 拖拽安装、首次启动提示、升级后的 Dock 图标与系统缓存、真实 Claude/Codex 账号连接、实际模型请求、鼠标键盘交互、长项目及多种音视频格式。原生快照不等同于这些人工操作；未执行项须在发布记录中列出。
