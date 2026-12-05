# Relay 发布与回滚

维护负责人：Elij-0402。唯一发布仓库：Elij-0402/Editroom。

## 合并与权限

- 所有产品变更通过 PR 进入 main。main 要求最新分支上的 `build` 检查成功、讨论解决，并禁止强推和删除；管理员同样受检查约束。
- 当前仓库只有一个维护者，因此不要求无法满足的第二人批准。维护者检查差异、CI 和验收限制后合并；这不等同于独立审查。
- 合并后自动删除远端功能分支；本地切回 main、快进更新，确认分支内容已合并后再删除本地功能分支。
- `relay-v*` 标签禁止修改或删除。创建标签前确认对应提交已进入 main，且 main 的 CI 成功。
- Actions 只使用固定提交 SHA 的官方 Actions。默认 token 只读；release 仅获 contents:write，失败告警任务仅获 issues:write。

## 发布

1. 在 PR 中更新应用版本及构建号，并新增 `docs/releases/relay-v版本-序号.md`。不能重复使用旧标签或构建号。
2. 完成配置测试、原生 UI 验收、构建和包校验。人工交互验收无法执行时必须在 Release 中说明；不得把原生截图当成鼠标 / 键盘验收。
3. 合并后确认 main 上的 CI 成功。使用干净的 main 创建附注标签并推送；当前发布例子为 `relay-v1.2.9-1`。
4. 工作流校验 Tag 与版本匹配、Tag 提交已合入 main，再运行全部测试。构建号和源码提交写入 `build-info.json`。
5. Release 先创建为草稿；上传限定文件并核对 GitHub digest 后公开。已经公开的 Release 只校验现有文件，不覆盖附件。失败草稿可重试；旧版没有这套元数据时不要用新发布器重建它。
6. 下载公开包，执行 `shasum -a 256 -c SHA256SUMS.txt`，验证 DMG、ZIP、解压 App 签名、arm64、版本 / 构建号和来源提交。安装启动及人工操作结果另行记录。

Release 附件：DMG、ZIP、SHA256SUMS.txt、build-info.json、acceptance-evidence.zip。验收证据只包含允许的日志、JSON 和 PNG，不包含本机凭据或测试夹具。Actions 副本保留 90 天，Release 副本长期保留。

`scripts/release.sh` 只构建 Relay 包；`scripts/publish.sh` 已禁用，防止误用上游发布地址、签名团队或 Sparkle feed。当前采用 ad-hoc 分发，正式 Developer ID 签名 / 公证需要维护者的 Apple 开发者证书及凭据另行配置。

## 失败通知

- PR 检查状态显示在 GitHub PR，当前任务由 T3 PR watch 跟进。
- main 或发布任务失败时，工作流创建按 run ID 去重的 Issue，分配给 Elij-0402，并附运行链接；不发送日志内容或密钥。
- Issue 分配提供仓库内可追踪提醒。个人邮件 / App 通知由账户设置决定，当前 API 无 notifications scope，不能声称邮件已送达。
- 负责人打开失败日志，确认代码、环境或发布问题；修复走新 PR。已公开版本不删除、不覆盖；问题解决后关闭对应失败 Issue。

## 回滚

触发条件：新版无法启动、项目读写异常，或本次 UI 导航阻断工作。先保存现场和日志，停止继续编辑受影响的原项目。

1. 保存并复制项目文件及关联素材到单独备份位置，退出 Editroom Relay。不要删除用户配置、素材、缓存或恢复文件。
2. 从 `relay-v1.2.8-2` 下载原始 DMG / ZIP 和 SHA256SUMS.txt，核对以下已验证的校验和：
   - DMG：`d870ad0480808e8abff5c6168ce7f31b78d4e6665aab831686efc76fb1b962e4`
   - ZIP：`56f228a45da5481b6162545a8278f835c51687404fb72b3dc7443538a1c2e124`
3. 旧包身份应为 `io.github.elij0402.EditroomRelay`、版本 1.2.8、build 30、arm64。保存新旧安装包；使用旧版替换应用，不修改用户项目或 CC Switch 凭据。
4. 仅打开项目副本，确认时间线、素材、保存与导出行为；若失败，保留原备份并停止回写。回退操作和结果记录在故障 Issue。
5. 代码层面从最新 main 创建回退分支，针对已合并变更执行 revert，提交 PR 并通过 CI；不要 reset / 强推 main，也不要移动旧 Tag。修复版本使用新的构建号和标签。

2026-12-05 已完成回退基线的下载、SHA-256、DMG / ZIP 完整性、解压签名与应用身份验证。尚未完成桌面安装、项目副本恢复或真实素材演练；不得把包验证称为完整恢复演练。
