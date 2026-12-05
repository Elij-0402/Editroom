# ZXQ Cut 1.3.0 · 独立品牌与许可完整分发

此版本是 Editroom Relay 的独立品牌更新，基于 Editroom 的 MIT 许可代码继续维护。版本 1.3.0，构建号 32；候选发布标签 `zxq-cut-v1.3.0-1`。

- 应用名称、图标、安装卷名、文档和扩展身份统一为 ZXQ Cut。几何标志及演示素材由本仓库脚本生成，来源可追溯。
- CC Switch 作为独立入口保留现有服务商配置集成；与官方 Codex 入口分别保存模型偏好。
- MCP 身份改为 `zxq_cut`，连接与断开保留上游 `editroom` 配置；不自动迁移旧共享连接。
- 补齐上游 MIT、Sparkle、TOMLKit、toml++、UTF-8 decoder 与 FFmpeg 许可。About 提供离线全文。
- FFmpeg 从锁定源码重新构建；附件提供精确源码、配置、构建脚本与哈希记录。缺少许可或来源材料会阻止打包。

## 安装及升级

Apple silicon、macOS 14+。打开 `ZXQ-Cut-macOS-arm64.dmg`，把 ZXQ Cut.app 放入 Applications；ZIP 包包含相同应用。当前采用 ad-hoc 签名，未完成 Apple 公证。

升级前备份项目、退出 Relay；安装后将旧 Relay 应用移至备份位置，避免相同 Bundle ID 的两份应用同时运行。Bundle ID `io.github.elij0402.EditroomRelay`、原有数据目录、`.room` / `.cutplay` 格式保持兼容。外部 Claude/Codex 客户端需要重新连接 ZXQ Cut。检查旧 `editroom` 连接的路径后再决定是否手动删除，不能误删上游应用的连接。

## 验证与附件

自动验收覆盖配置隔离、MCP 身份、项目读写、短片导出、原生 UI 渲染及 ZIP/DMG 中的实际应用。结果见本次 Release 的 `acceptance-evidence.zip`。原生渲染不等于鼠标键盘操作或真实 AI 服务商调用验收。

附件包括应用 DMG/ZIP、`ZXQ-Cut-licenses.zip`、`ffmpeg-9.1-corresponding-source.tar.gz`、`build-info.json`、`SHA256SUMS.txt` 和验收 ZIP。安装前验证校验和；FFmpeg 对应源码须与二进制持续提供下载。

本版本未改变全部上游编辑引擎；不能据此声称所有功能原创或全部引擎场景均已测试。首次生产发布还应确认真实账号连接、安装/升级操作、名称商标检索与分发地区要求。

## 归属

Original software: Copyright (c) 2026 Wonder Assembly LLC. Based on Editroom under MIT; independently maintained by Elij-0402. 上游及依赖的完整许可随应用和附件保留。本项目与上游、Anthropic、OpenAI 或 CC Switch 无隶属或官方合作关系声明。
