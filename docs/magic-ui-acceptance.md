# Magic / CC Switch 验收

## 变更边界

产品改动位于 `Editroom/UI/MagicPopover.swift`。顶部提供 Claude、Codex、Local、CC Switch 四个入口。
Codex 和 CC Switch 仍共同使用 `MagicAgent.Tab.chatgpt`，分别设置原有的 `useCodexConfiguration` 值。
不新增执行后端、配置文件、存储键或历史记录类型；配置解析、认证、CLI 启动、MCP、模型偏好和剪辑逻辑保持原样。

界面复用 `Theme`、提示词输入、模型与推理强度控件和主按钮。刷新、灵感、历史使用同一圆形图标按钮，包含悬停、焦点和禁用样式。
提示词初始高度为 100 点，原有最大高度 198 点及键盘、提及、历史操作保持不变。

## 自动验收

在装有完整 Xcode 的 Apple silicon Mac 上运行：

```sh
swift test
python3 scripts/test-magic-ui.py
bash scripts/build-relay.sh
bash scripts/verify-relay.sh
```

若默认选择了 Command Line Tools，可为上述命令设置 `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`。

- 配置测试：导入 CC Switch 模型、隔离执行配置、刷新服务商、错误脱敏及凭据检查。
- 原生 UI 验收：旧偏好恢复、四入口映射、草稿和提及保留、官方/服务商模型偏好隔离、运行中连接方式限制、配置不被导航改写、错误配置回退。
- 原生渲染：Dark、Grey、Amber、Light，官方 Codex、Claude、Local，长服务商及模型名、无推理强度、错误配置、长提示词。
- 安装包：Release 构建、ad-hoc 签名、SHA-256、DMG/ZIP 完整性、解压后 App 签名、arm64 和 bundle ID。

UI 验收脚本把当前源码复制到 `build/magic-ui-acceptance/source`，仅在副本的启动入口注入测试调用。
它不替换业务类，不删除自测代码；使用独立 bundle ID、虚构配置和拒绝执行的 CLI 夹具，不触发真实 AI 请求。
`build/acceptance/magic-ui/source-manifest.json` 记录参与验收的产品源码 SHA-256；`results.json` 记录断言和图片尺寸。

## CI/CD

`Build Editroom Relay` 在 `main`、`Feture` push、PR 和手动运行时执行上述流程。任一步失败都会阻止打包/发布继续。
失败时也上传已有验收证据，保留 90 天；成功发布另附验收 ZIP 长期保存：

- `Editroom-Relay-acceptance`：配置测试、UI 构建/测试、Release 构建及安装包校验日志；UI 结果 JSON、源码清单和 PNG。
- `Editroom-Relay-macOS-arm64`：DMG、ZIP、SHA256SUMS.txt，仅在成功后上传。

普通分支和 PR 不创建正式 Release。发布仍由 `relay-v*` 标签或手动 `release_tag` 触发，并依赖构建成功。
发布前校验标签提交已合入 main、版本匹配且有专属发布说明；旧版发布包保留原文件，不用新发布器覆盖。
来源提交、版本和构建号记录在 `build-info.json`，包校验核对该信息；公开 Release 不覆盖附件。
合并、分支清理、失败通知和回滚操作见 [发布与回滚](release-operations.md)。

## 人工验收与范围

安装本次产物后检查：四入口顺序和选中状态；CC Switch 刷新；模型/推理菜单；输入与 `@` 提及；灵感/历史菜单；键盘焦点；实际运行时禁止切换 Codex 连接方式；四种主题及 Auto 跟随系统。

自动原生截图用于检查布局与主题，不替代鼠标/键盘交互验收。真实服务商调用、付费 API、外部账号登录、全视频引擎自测及 Apple 公证不属于本次 UI 自动验收；未执行时不得宣称已通过。
