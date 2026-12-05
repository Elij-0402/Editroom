# ZXQ Cut 发布、迁移与回滚

维护负责人：Elij-0402。发布目标：`Elij-0402/ZXQ-Cut`。应用版本 1.3.0，构建号 32，候选标签 `zxq-cut-v1.3.0-1`。这份文档不表示候选版本已经公开。

## 发布步骤

1. 通过 PR 将产品变更合入 main；检查构建、差异和未覆盖的验收项目。确认 GitHub 仓库 slug、描述、topics 已切换，社交预览使用 `docs/brand/social-preview.png`。
2. 同步两种构建配置中的版本和构建号，以及 `docs/releases/zxq-cut-v版本-序号.md`。使用独立 tag 前缀；历史 `relay-v*` 标签及文件保留。
3. 执行 Swift、Python 回归测试与原生 UI/短片导出验收，再构建和校验 ZIP/DMG。真实账号、安装、升级和长期项目仍需人工验收。
4. 确认干净工作树中的提交已进入 main。用新的附注标签触发发布；`validate-release.sh` 要求 tag 与应用版本一致且提交属于 origin/main。
5. 发布器只接受本仓库与 `zxq-cut-v*` 标签，拒绝缺少附件、脏工作树构建及源码提交不匹配。先上传草稿、校验 GitHub digest，再公开。已经公开的版本只核验，不覆盖原始附件。
6. 发布后下载所有附件，校验 SHA-256。安装包内须保留完整许可；FFmpeg 对应源码须与二进制在同一 Release 持续可下载。

附件：`ZXQ-Cut-macOS-arm64.dmg`、同名 ZIP、`ZXQ-Cut-licenses.zip`、`ffmpeg-9.1-corresponding-source.tar.gz`、`build-info.json`、`SHA256SUMS.txt`、`acceptance-evidence.zip`。

`build-info.json` 记录版本、构建号、提交、工作树状态和构建输入指纹。包校验会只读挂载 DMG，与 ZIP 逐文件对照，再核验许可、底片、安装图标及 FFmpeg 签名以外的内容。验收 ZIP 不包含凭据或测试配置夹具。

验收归档要求原生结果通过、截图存在，原生验收与安装包的输入指纹均与当前源码一致，且包验证日志对应当前干净构建。脚本、测试或构建输入发生变化后须重新验收、打包和验证，不能复用过期证据。

脚本保留 `build-relay.sh`、`verify-relay.sh` 等入口；`release.sh` 只构建，`publish.sh` 禁止使用原上游发布流程。当前为 ad-hoc 签名，未完成 Developer ID 签名/公证；自动更新没有连接上游 feed。

## 许可材料维护

- 根 LICENSE 和 `Licenses/Editroom-MIT.txt` 必须保持上游原文，不能替换为维护者的姓名。
- 更改依赖版本时，重新核查锁定版本的 LICENSE 和内嵌通知；同步 `license-dependencies.json`、完整许可、NOTICE、副本、离线 HTML 及 `licenses-manifest.json`。只改哈希来绕过检查不构成审查。
- 更换 FFmpeg 时更新 source.json、源码包和配置，使用锁定脚本重建生成 build-record；禁止将来源不明的预编译程序塞回 Vendor。
- 历史 Relay 安装包缺少分发材料这一问题不能靠新包倒推解决。需单独追溯旧二进制的确切来源，补公告/许可/对应源码或提供升级说明；本次重编译源码包不能冒充旧二进制的对应源码。保留旧校验和，不静默替换已公开二进制。
- 两份历史 Relay 包的校验和、依赖版本和 FFmpeg 二进制来源已经核对；发现旧 FFmpeg 的最低部署目标为 27.2。更正稿及补充包说明见 [历史分发补充](releases/historical-relay-notice-2026-12-05.md)，当前尚未改动公开 Release。

## Relay 升级迁移

- 先备份项目及关联素材，退出 Relay。安装 ZXQ Cut 后，将旧应用移到备份目录；两者共享 `io.github.elij0402.EditroomRelay`，不要同时运行。
- 保留 `~/Library/Application Support/Editroom Relay` 及原有偏好；继续读取 `.room` / `.cutplay`。内部 target/module/scheme 名称不作为外部产品品牌。
- 外部 AI 客户端重新连接 ZXQ Cut。新 MCP 名 `zxq_cut`、启动器 `zxq-cut-mcp`、扩展 `ZXQ-Cut.mcpb`。已有 `editroom` 条目不自动改写或删除。
- 人工检查旧条目的 command/args 或 URL：指向上游 Editroom 的保留；指向旧 Relay 的，在备份后按需手动停用。Codex 新连接会保存首次备份 `config.toml.before-zxq-cut`。
- 手工设置的 `zxq_cut` 条目及被混入其他设置的托管区块会拒绝自动改动。先查看错误、备份配置，再人工整理；不要删除全部配置重试。
- fork 保留的 MCP 端口为 47921，上游为 47920。此变更不迁移网络端口。

## 回滚

1. 保存并复制项目和关联素材，退出 ZXQ Cut。保留数据、偏好和恢复目录。
2. 优先使用自己留存且已验证的 Relay 安装包；历史基线为 `relay-v1.2.8-2`（版本 1.2.8、build 30）。
3. 原已核验 SHA-256：DMG `d870ad0480808e8abff5c6168ce7f31b78d4e6665aab831686efc76fb1b962e4`；ZIP `56f228a45da5481b6162545a8278f835c51687404fb72b3dc7443538a1c2e124`。这些只验证旧包身份，不代表历史许可证缺口已经补齐。
4. 使用项目副本验证打开、编辑、保存和导出；旧版若不兼容，停止回写原项目。必要时重新连接对应版本的 AI 扩展。
5. 代码修复通过新的 PR、构建号和标签交付，不强推 main、不移动历史 tag、不覆盖旧附件。

自动原生验收覆盖项目往返与短片导出，不是完整人工回退演练。发布商标清算、Apple 公证及真实服务商操作需另外确认。

## CI 管理

Actions 使用固定提交 SHA；构建默认只读，发布任务限 contents:write。已有失败告警任务仅对指定仓库的 main/发布失败创建去重 Issue；不在本次本地验收中发送通知。保护规则应同时覆盖旧 `relay-v*` 与新 `zxq-cut-v*`，防止已公开标签被改写或删除。
