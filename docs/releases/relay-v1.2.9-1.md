# Editroom Relay 1.2.9 · CC Switch 独立入口

构建号：31。支持 Apple silicon Mac、macOS 14 及以上。

## 更新

- Magic 顶部入口统一为 Claude、Codex、Local、CC Switch。
- CC Switch 使用独立服务商信息行，刷新、灵感和历史按钮采用统一样式。
- 原有 AI 配置读取、认证、模型偏好、请求执行及剪辑逻辑保持不变。
- 发布包附带来源提交、构建信息、SHA-256 和自动验收证据。

## 安装与验证

下载 DMG，将 Editroom Relay 拖入 Applications；更新前保存项目并退出旧版本。ZIP 提供同一应用。
`SHA256SUMS.txt` 可用于验证下载；`build-info.json` 记录源码提交、应用版本和构建号。
`acceptance-evidence.zip` 包含本版本配置测试、原生 UI 断言、渲染图、构建和安装包校验日志。

本版继续使用 ad-hoc 签名，尚未取得 Apple Developer ID 签名或公证，首次启动可能需要在“隐私与安全性”中允许打开。
自动验收覆盖配置、入口状态与原生布局，不代表已完成人工鼠标 / 键盘交互、真实供应商调用、Apple Intelligence 或全视频引擎验收。
Relay 已禁用上游自动更新，检查更新会打开本仓库下载页。

## 回退

如遇回归，先保存并复制项目及关联素材，退出应用后安装 `relay-v1.2.8-2` 的原始安装包。
用项目副本确认可打开，保留原项目备份；详细步骤见 `docs/release-operations.md`。
