# Editroom fork 发布前原创性与合规自查

> 本文保留初审证据及当时的候选名称。FrameWeave 已放弃；最终主名为 ZXQ Cut。后续修复和验收状态见 [实施报告](2026-12-05-implementation.md)，本文历史计数不代表修复后的文件计数。

审查日期：2026-12-05（Asia/Shanghai）。结论：建议暂缓下一次公开 Release，先补齐随包许可、FFmpeg 对应源码分发安排、素材权属记录及产品身份隔离。现有证据不足以宣称“全部原创”或“保证不侵权”，也不能仅凭文件相同就判定侵权。本次为发布前自查建议，不替代正式法律意见。

按“许可上必须修复 / 为独立品牌建议替换 / 兼容性需要保留”分类的执行版及原创视觉方案，见 [文件处理结论与原创视觉方向](2026-12-05-file-treatment-and-creative-direction.md)。工程身份缺陷在执行版单列，不应视为许可证本身的要求。

本次完成代码与资源对比、GitHub 元数据/Release 查询、静态代码检查、本地 DMG 只读挂载检查、本地与已发布 ZIP 内容检查；没有替换产品名称、改写许可证、改动线上设置或发布新版本。

## 一、对比结果

### 1. 基准与范围

| 对象 | 实际核验结果 |
|---|---|
| 上游 | `robbietilton/Editroom`；默认分支 `main`；HEAD `afefad18e691695443f571d001a69f16e6eaea5c` |
| 本仓库 | `Elij-0402/Editroom`；GitHub 确认为上述仓库的 fork；默认分支 `main`，远端 HEAD `1d8f7c3251915e2c86c84e371c3ac42f9503e7de` |
| 本次主要审查对象 | 本地 `Feture` 分支，HEAD `9a5d7975f9a0549fd489e702e48c973067f494eb`；版本 1.2.9，build 31；审查开始时工作区干净 |
| 上游最新 Release | `v1.2.8` / `Editroom 1.2.8`；发布时间 2026-12-05 05:56:03 +08:00（UTC 为 12 月 4 日）；tag 指向 `095297810fbb0a231b522301c5e7b7a19dad95a9`，与 main 不是同一提交 |
| 本仓库当前 Latest | `relay-v1.2.8-2` / `Editroom Relay 1.2.8-2 · 黑金 ZXQ 图标版`；2026-12-05 11:13:26 +08:00；另有预览版 `relay-v1.2.8-1` |
| 主要历史版本 | `v1.0`（2026-11-24 22:54:57 +08:00）、`v1.1`（2026-11-28 06:34:03 +08:00）、`v1.2`（2026-12-01 05:59:26 +08:00），以及全部 29 个上游 tag 的文件树 |
| 待发布产物 | 本地 `dist/` 中 1.2.9/build 31 的 DMG、ZIP；`build-info.json` 对应本地审查提交 |

重要差异：本地 HEAD 与远端默认分支并非同一文件树，存在 9 个修改文件、7 个新增文件。应用 Swift 源码相同，但版本号、发布保护、许可检查将要修改的脚本等必须以最终合并提交重新验收。不能把本地 1.2.9 当作已经公开发布的版本。

文件树比对（相同指同路径、同 Git blob；修改包括文本和二进制变化）：

| 上游基准 | 完全相同 | 已修改 | 本分支新增 | 从上游删除 |
|---|---:|---:|---:|---:|
| v1.0 | 52 | 68 | 33 | 0 |
| v1.1 | 58 | 72 | 23 | 0 |
| v1.2 | 79 | 54 | 20 | 0 |
| v1.2.8 tag | 93 | 41 | 19 | 0 |
| 默认分支 main | 94 | 40 | 19 | 0 |

本地共 153 个已跟踪文件，其中 90 个 Swift 文件，63 个与上游 main 完全一致。多数修改过的核心源码仍高度相似，改动主要落在供应商接入、运行环境/缓存隔离、兼容性和 UI。该统计不是“原创率”，不能用来计算法律风险；新增路径也不证明内容独立创作。

完整逐文件记录见 [file-inventory.md](2026-12-05/file-inventory.md)，精确 blob 与改动文本相似度见 [file-inventory.json](2026-12-05/file-inventory.json)，29 个标签与默认分支的统计见 [version-comparison.json](2026-12-05/version-comparison.json)。

### 2. 逐项结果与处理方向

标记说明：**必须**＝已识别的许可缺口或本次建议的发布阻断项；**建议**＝为了实现独立原创品牌的产品决策，不表示法律一律禁止沿用；**保留**＝合法复用/必要归属或兼容；**确认**＝证据不足需人工确认。对已经替换、未发现或不适用项不强行标成相同。

| 项目、路径或配置 | 相同程度与证据 | 风险 | 是否必须修改 | 修改及原创方向 |
|---|---|---|---|---|
| 仓库名称与 slug | 完全一致：双方均为 `Editroom`，owner 不同 | 中：来源混淆，非侵权定论 | 建议；无品牌授权时作为本次独立品牌发布门槛 | 改为自有名称，例如待检索的 `zxq-frameweave`；GitHub fork 关系保留 |
| 仓库 description | 高度相似：`Fast and powerful video editing for Mac`，fork 仅多末尾空格 | 中 | 建议替换 | “面向 Apple silicon 的视频编辑器，新增 CC Switch 服务商接入与可核验发行流程；独立维护，基于 Editroom。” |
| topics、homepage | topics 双方均为空，不能视为抄袭；fork homepage 为空，上游指作者网站 | 低 | 不强制；建议补充 | `macos`、`swiftui`、`video-editor`、`mcp`、`ai-assisted-editing`；homepage 指自有文档 |
| README 正文 | 已重写为中文；产品定位仍基于上游；缺少醒目的上游项目和独立维护声明 | 中 | 必须澄清来源与新增范围；无需为降重重写所有功能词 | 第一屏突出自有品牌；“基于 Editroom（MIT）的独立衍生项目”；分开写继承功能与新增功能 |
| README/文档截图 | 完全一致：`docs/screenshot.webp`；画面标题仍为 Editroom，含人物、视频缩略图与音乐轨信息 | 高：素材权属与展示来源未核实 | 必须替换或取得可复用授权证据；独立品牌建议重拍 | 使用自摄/有明确许可的素材，截图当前构建与新增入口；保存素材授权 |
| 新增说明文档 | `docs/magic-ui-acceptance.md`、`docs/release-operations.md`、`docs/releases/relay-v1.2.9-1.md` 上游无对应文件 | 低；文档中的品牌残留为中 | 品牌迁移时同步改 | 保留真实验收边界、维护人、回退步骤 |
| LICENSE | 完全一致：MIT，`Copyright (c) 2026 Wonder Assembly LLC` | 低；删除/改为自己则高 | **保留，禁止覆盖归属** | 另增衍生项目说明及修改部分版权，避免声称拥有全部源代码 |
| 分发包中的许可 | 本地 ZIP、只读挂载的 DMG 和已发布 1.2.8-2 ZIP 均未发现 LICENSE/COPYING/NOTICE/Credits 等许可文件；About 只有 FFmpeg 名称与链接 | 高：可见分发合规缺口 | **必须** | 在 `.app/Contents/Resources/Licenses/` 内打包完整上游 MIT 与依赖通知；About 可离线阅读 |
| FFmpeg | 二进制、VERSION、README、构建脚本与上游相同；实际 `-version` 为 9.1，未显示 enable-gpl/nonfree；独立进程调用、FFmpeg 自身静态构建 | 高：没有随 Release 提供对应源码与完整许可材料 | **必须** | 对应 9.1 源码、补丁（无则声明）、配置/编译说明、校验和、完整许可一同发布；核对二进制来源，必要时用核验源码重建 |
| Sparkle 2.10.1 | 上游依赖保留；其 LICENSE 含多位作者及 BSD、MIT、zlib 风格等组件条款 | 高：只写“Sparkle MIT”不足以代替完整通知 | **必须** | 拷贝实际锁定版本的完整 LICENSE（含 EXTERNAL LICENSES），不要仅复制首段 |
| TOMLKit 0.6.0、toml++ | fork 新增依赖；TOMLKit 为 Jeff Lebrun MIT，内嵌 toml++ 有 Mark Gillard 及其他通知 | 高：编译进应用的依赖通知未随包提供 | **必须** | 从锁定 commit 提取完整许可证和内嵌第三方通知；包括 toml.hpp 内相关许可 |
| 代码与目录 | 完全一致/高度相似：Editroom/{App,Engine,Model,UI,Magic,MCP}；详细至每文件见清单 | 低，前提是履行许可 | **保留**；无须为了原创率重写 | 以来源清晰和真实新增功能建立原创性；不删作者历史/许可头 |
| 包名、模块名、scheme | `PRODUCT_MODULE_NAME = Editroom`、scheme/target `Editroom` 沿用；`EditroomCodexSupport` 为新增包名 | 低：内部标识；对外 SDK 时另评估 | 内部可保留，品牌统一时可分阶段改 | 新增公开模块用自有命名；整体改目录需同步 project/测试/脚本 |
| 应用名/显示名 | 高度相似：构建产品 `Editroom Relay`；窗口 `Window("Editroom")`、`About Editroom` 仍完全沿用 | 中：增加 Relay 仍突出上游主品牌 | 建议统一为独立品牌；无授权时作为发布门槛 | 同步 PRODUCT_NAME、CFBundleDisplayName、CFBundleName、窗口、菜单、About、设置、导出提示 |
| Bundle ID/Application ID | 已隔离：上游 `com.wonderassembly.Editroom` → `io.github.elij0402.EditroomRelay`；AgentConnect fallback 仍是上游 ID | 中；实际主 ID 冲突风险低，fallback 待修 | 必须修 fallback；新品牌 ID 可选、需迁移方案 | 新项目可用 `io.github.elij0402.FrameWeave`（示例）；已发布用户可保留现有 ID，勿为表面改名破坏升级 |
| 项目文件类型与 UTI | 完全一致：Info.plist 中 `com.wonderassembly.editroom.project`、`UTExportedTypeDeclarations`、Owner、`.room`/`.cutplay` | 中：文件所有者声明与共存冲突 | 必须纠正类型归属；兼容标识可保留 | 上游格式改为 imported type、相应 rank 用 Alternate；新格式才定义自有 UTI 与扩展名；不要假改旧格式身份 |
| 版本号与 tag | 最新 fork 使用 `relay-v1.2.8-2`，本地 1.2.9/build 31；保留 29 个上游历史 tag | 低：版本数字非品牌专属；来源表达不清可升中 | 不应删除或移动历史 tag；新 tag 建议自有前缀 | 例如 `frameweave-v1.3.0`、build 32+；明确基于上游 1.2.8，勿暗示上游 1.3.0 |
| Release 标题、说明与附件 | 已新增内容；标题仍以 Editroom Relay 为主；最新说明有社区二改定位；待发布说明未明确上游基线 | 中 | 建议品牌替换；必须如实说明来源、限制及许可附件 | 标题“帧织 1.3.0｜CC Switch 独立入口与发布校验”；附件使用自有前缀；历史说明保留历史语境 |
| 作者与贡献者 | Git 历史保留 Robbie、Max Milne、Naveen Holla、Elij-0402；NSHumanReadableCopyright 为空；MCP manifest author 为 Editroom | 中；隐去上游许可归属则高 | 保留 Git/许可归属；必须补充准确 credits | 区分“上游软件：Wonder Assembly LLC 及贡献者”“本分支维护/新增修改：Elij-0402”；不把 upstream author 当作本版发布者 |
| 下载链接、徽章 | README 下载指 fork；未发现 README 状态徽章；appcast.xml 完全继承上游下载地址及签名 | 中：误导/误发；当前自动更新已禁用 | 必须隔离旧 appcast，链接按新 slug 同步 | 活跃更新源/徽章只指自有仓库；署名/协议/依赖链接保留；新更新系统用自有签名密钥 |
| CI/CD | `.github/workflows/build-relay.yml` 为 fork 新增；本地发布脚本已替代/禁用上游发布器 | 低；品牌/仓库重命名未同步时为中 | 同步必要配置，禁止照搬上游凭证 | 改仓库 allowlist、artifact 名、tag 规则、Release 模板、下载链接及测试；不运行旧版本上游 publisher |
| Issue/PR 模板 | 两边当前树均未发现模板 | 低/未发现 | 不需要“替换”不存在文件 | 可新增自有模板，询问产品版本、供应商类型、重现步骤；提醒隐藏密钥；上游问题转介应人工判断 |
| 社交预览图 | GitHub GraphQL：双方 usesCustomOpenGraphImage=false，均为 GitHub 自动生成图，链接不同 | 低；标题/description 仍会继承品牌问题 | 建议新增原创封面 | 上传自有品牌+真实功能图；核对分享缓存；不能误称已查到复制自定义图 |
| 仓库图标 | README 原 icon.png 完全沿用且仍在树中；当前 README 已显示 relay-icon.png；GitHub 仓库通常展示 owner 头像 | 中；owner 头像素材来源未知 | 旧图退出宣传；头像权属人工确认 | 使用自有标记；不必为了单仓库盲改整个账号头像；README 图与社交图分开配置 |
| App 图标 | 10 个 appiconset PNG 均已变化；新黑金 ZXQ/轨道/播放图形与上游橙色奔马胶片图明显不同；源码为 docs/relay-icon-artwork.png | 中：相对上游已区别，但第三方来源未知 | 已完成替换；**必须确认权属** | 保存创作/委托/素材/生成工具商用条款记录；如无法证明，重新设计自有几何标记 |
| 安装图标与 DMG 背景 | scripts/dmg/background{,@2x}.png 完全一致；当前 DMG 只含 app 与 Applications 链接，无 .VolumeIcon.icns，也未使用旧背景 | 低至中：当前旧背景未分发 | 清理闲置旧宣传资产；卷图标不是法定义务 | App 图标可随包显示；若增加卷图标/安装背景，以同一原创视觉导出；验证真实 DMG 而非只看 Assets |
| 启动图、开屏 | 未发现独立 launch/splash 资产或 storyboard；design/first-launch-mock.* 属上游设计稿 | 低/未发现实际开屏 | 不要误报为已使用开屏图 | 如将来新增，使用自有视觉；设计稿退出当前产品宣传 |
| Base.mp4 | 完全一致；代码明确为引擎底片，媒体检查为 64×64、1 秒、10 帧，抽帧黑色，无音轨 | 低：技术资源，不是品牌演示素材 | **保留** | 如要自行生成，保持时长/编码/轨道需求并做导出回归；不能直接删除 |
| design/ 设计图 | 多张 PNG/HTML/Swift 完全沿用上游；8 张 PNG 同 blob | 中：作为新设计成果宣传会误导 | 可保留有署名的来源参考；品牌发布建议移出活动资料 | 标注 upstream reference；新 UI 展示由实际新版本重新采集，旧图不作为“原创设计” |
| UI、AI 提示与品牌文案 | SettingsView/MagicAgent/MCPServer/AgentConnect 大量 Editroom 文案仍相同或高度相似 | 中 | 外显文案建议替换，内部通用功能词可保留 | “打开帧织”“让已连接的 AI 助手编辑当前项目”；不声称官方联名 |
| MCP 身份/用户配置键 | manifest name、serverInfo、Codex [mcp_servers.editroom]、Claude mcpServers/editroom 均沿用；删除函数会移除该键 | 高：共存时有配置覆盖/误删除风险，独立于侵权判断 | **必须隔离或实现明确迁移** | 改 `zxq-frameweave` 等自有 server key；同步 launcher/manifest/tool prefix/header/prompt；旧键仅在验证其路径属于本 fork 后迁移 |
| 第三方品牌词 | Claude、Codex、ChatGPT、CC Switch、Apple 等用于集成说明 | 中，具体授权/使用方式需确认 | 事实性兼容说明可保留；不得据此推定 logo 使用权 | 写“兼容……配置/CLI”；避免“官方合作/官方认证”；仅在实际适用时注明非关联 |

## 二、风险与合规判断

### A. 可以合法保留的内容

1. MIT 允许在遵守通知义务的条件下复制、修改、分发和销售。无需通过改变量名、打乱目录或降低重复率才能发布。必须保留原版权通知及完整许可文字，确保源码和二进制分发均满足条件。
2. 根目录 LICENSE 中的 Wonder Assembly LLC 不能被替换为维护者姓名。可在单独 NOTICE/credits 中为自己实际拥有的新增修改署名；不要替上游重新授权，也不要把整个衍生软件标为“100% 自研”。Git 作者历史应保留，不以清洗历史制造原创印象。
3. 必要归属、上游仓库链接、依赖名称与许可证、格式兼容标识、历史版本引用均可保留。关于 MIT 的致谢链接是推荐透明做法；法律最低要求与额外营销说明不应混为一谈。
4. `.room`/`.cutplay` 兼容、引擎 Base.mp4、内部类名/目录以及已授权通用 UI 逻辑，没有为了品牌独立而全部删除的必要。

### B. 发布前应阻断的问题

**P0-1 随包许可不完整。** 本地 ZIP 的 Resources 只有图标、Assets.car 和 Base.mp4；DMG 根只有应用与 Applications 链接。已公开的 1.2.8-2 ZIP 同样没有找到许可文件，其 SHA-256 与 GitHub 返回的 digest 一致：`56f228a45da5481b6162545a8278f835c51687404fb72b3dc7443538a1c2e124`。About 的外链不等于随副本附带完整 MIT/第三方通知。建议停止扩大旧包分发，发布修复版本，并在旧 Release 增加补充许可材料和迁移说明；不要悄悄替换同名资产导致既有校验和失真。未逐个展开所有历史 DMG，不能声称已审完全部历史二进制。

**P0-2 FFmpeg 分发材料缺口。** 仅提供 ffmpeg.org 下载主页和 configure 脚本，不足以让本次包的对应源码可核验。实际源码地址 9.1 tar.xz 在审查时可访问，但没有证明仓库二进制就是由该原始包无改动构建。优先从校验过的源码重新构建，发布源码归档、patch/无修改说明、构建参数和第三方许可。独立启动 FFmpeg 不自动要求把 Swift 主应用改成 LGPL；也不免除对 FFmpeg 二进制本身的义务。FFmpeg 官方链接场景清单里的“动态链接”要求不能机械套用到此处的独立命令行架构，具体适用条款、静态组成部分及目标市场专利事项需专业人员确认。

**P0-3 对外素材权属待证。** README 仍使用上游含人物/媒体内容的截图。根 MIT 不能证明上游拥有或可再授权图片中每段视频、人物肖像、音乐及第三方标志。新 ZXQ 图标与上游图标不同也不等于其素材来源已清算。发布前采用有明确权属的替代资产或取得授权记录。

**P0-4 产品身份仍冲突。** 主 Bundle ID、缓存路径和端口已部分隔离，但外部 MCP 配置键仍沿用上游。应防止连接/断开本 fork 时影响原版；当前“可并存”说明要在配置层面验证。

**P1 品牌混淆与声明准确性。** Editroom Relay、同 slug、同描述及窗口名使用户仍可能理解为上游官方支线。MIT 文本不提供明确商标授权，且著作权许可不应被当作商标许可。没有取得明确品牌许可时，本次建议使用独立主品牌，Editroom 仅在来源/兼容性说明出现。是否构成法律上的商标侵权取决于权利、市场、识别力和混淆等具体事实；未查询到注册信息不代表名称可以自由使用。

### C. 人工确认事项与边界

- 确认发行主体、目标国家/地区、收费方式、商标许可及是否存在上游另行品牌政策。对 Editroom 和候选名进行相关市场的同名/近似字音/字形/服务类别检索；本次未完成 CNIPA、USPTO、EUIPO/WIPO 全面检索或法律清算。
- 确认新 ZXQ 图标的作者/委托协议/生成平台及输入素材权利；截图内视频、音乐、字体、人物授权；GitHub owner 头像来源。Git 提交时间仅证明引入，不证明权属。
- 确认 FFmpeg 的二进制与源代码对应关系、实际链接的组件与分发条款；系统自带库与真正随包分发的库应区分。多媒体专利不在本次代码相似度审查的可确认范围内。
- GitHub 社交图 API 已核验为自动生成，未访问账号设置 UI；未做商店页、其他官网、私有素材库或所有历史发行包的全面审查。
- 未运行应用 UI 交互验证；Finder/Dock/Launchpad/首次打开/文档图标与双应用共存需要最终构建人工检查。静态确认窗口和菜单残留不等于已执行这些操作。
- 本次网页检索工具未返回可引用结果；FFmpeg 法律页、USPTO 混淆说明及 LGPL 原文另经直接抓取核验。MIT 依据仓库许可全文及依赖锁定版本文件。没有据此作出候选品牌可注册、可商用的保证。

## 三、可执行修改清单

以下以尚未清算的候选 **帧织 / ZXQ FrameWeave** 作配置示例。先确定品牌和发行主体，再一次性修改所有活动发布入口。不要无差别全局替换 LICENSE、依赖文字、Git 历史或兼容格式标识。

| 优先级 | 文件/配置/资源 | 具体动作 | 验证方法 |
|---|---|---|---|
| P0 | 新增 `NOTICE.md`、`THIRD_PARTY_NOTICES.md`、`Editroom/Resources/Licenses/` | 根 LICENSE 保持原文；加入上游完整 MIT、Sparkle 完整 LICENSE、TOMLKit、toml++ 内嵌通知、FFmpeg LGPL 文本与构建来源；新增部分署名确认权利主体后填写 | 上游 LICENSE 哈希一致；逐项对照锁文件和实际包内 Frameworks/二进制；离线打开许可文件 |
| P0 | `Editroom.xcodeproj/project.pbxproj`、`scripts/build-relay.sh` | 许可证纳入 Copy Bundle Resources，或在签名前复制进 `.app/Contents/Resources/Licenses/`；签名后不再修改 bundle | 解压 ZIP 和挂载 DMG 分别确认完整文件内容；`codesign --verify --deep --strict` |
| P0 | `Editroom/App/EditroomApp.swift` AboutPanel、构建版权字段 | 显示上游归属与本分支维护信息，提供离线第三方许可入口；版权字段勿仅填自己覆盖上游 | 断网打开 About/许可，确认可读；核对构建后 Info.plist |
| P0 | `Vendor/ffmpeg/README.md`、`scripts/build-ffmpeg.sh`、新增源码归档/构建记录 | 固定源码 URL/版本/哈希，归档完整源码及 patch，记录未修改状态或实际修改；Release 提供对应源码下载 | `ffmpeg -version/-buildconf/-L` 与记录相符；源码离线可解压，构建流程可复现；源码缺失即阻断发布 |
| P0 | `Editroom/MCP/{AgentConnect,MCPServer,MCPBridge}.swift`、`Editroom/Magic/MagicAgent.swift`、`Editroom/UI/SettingsView.swift` | 独立 server key、extension name/author、launcher、工具前缀与连接提示；修复 Bundle ID fallback；迁移前校验旧键所属程序 | 在隔离 HOME 测试环境同时放入原版与 fork 配置，连接/断开 fork 后原版配置字节不变；实际双应用共存测试 |
| P0 | `docs/screenshot.webp`、`docs/relay-icon*.png`、AppIcon 目录、design/ | 当前版本使用有权素材重拍截图；建立 `docs/asset-provenance.md` 记录每项来源、作者、许可、证明与衍生过程 | 对照资产台账逐文件核验；检查画面、文件元数据、隐私/密钥和人像授权；不要用仅改色的上游图替代 |
| P1 | GitHub repository.name/description/topics/homepage | 经品牌检索后统一新 slug/描述/文档；保留 fork 来源关系；上传原创 social preview | 重新读取 API/GraphQL，检查 README/download/Actions/分享图链接及重定向，不依赖旧地址永久有效 |
| P1 | `Editroom.xcodeproj/project.pbxproj`、`Editroom/App/EditroomApp.swift`、`Editroom/UI/SettingsView.swift`、`Editroom/MCP/AgentConnect.swift` | 统一产品名、显示名、可执行文件名、Window、About、manifest 描述与 author；内部模块改名可另做 | `xcodebuild -showBuildSettings`、构建后 Info.plist；菜单/窗口/扩展列表逐屏检查 |
| P1 | `Info.plist`、`Editroom/Model/EditorModel.swift` 的文件类型声明与读写 | 保留旧格式兼容，使用 UTImportedTypeDeclarations 声明上游类型，不自称上游类型 Owner；新增格式另设自有 UTI | 用副本打开/保存旧 `.room/.cutplay`；并存安装不抢默认关联；新格式导入导出回归 |
| P1 | Bundle ID、Application Support 路径与升级迁移 | 保留现有已隔离 ID 可降低升级风险；若换新 ID，迁移偏好/缓存/恢复/MCP，不接管原版数据；旧路径保留备份 | 新装、旧版升级、两版并存、回退各测一遍；不删除原用户项目 |
| P1 | `.github/workflows/build-relay.yml`、`scripts/{build-relay,verify-relay,validate-release}.sh`、`scripts/publish-relay.py`、`Tests/ReleaseTools/test_release.py` | 同步仓库 allowlist、新 tag 正则、artifact 名、app 路径、Release 标题与源码/许可附件要求；改品牌不移除发布保护 | 负向测试缺许可证/错仓库/错 tag/错来源会失败；正常 tag 仍可发布到正确 fork；先 draft 验收 |
| P1 | `appcast.xml`、`Editroom/App/Updates.swift` | 删除活动根的闲置上游 feed 或移入注明来源的历史参考；继续关闭上游更新；若以后启用自动更新，用自己的 feed/密钥 | 安装包没有上游 SUFeedURL/SUPublicEDKey；Check for Updates 只打开本仓库；不可复制上游签名来签自己的包 |
| P1 | `scripts/dmg/background*.png`、AppIcon/DMG 卷图标 | 旧背景退出活动资源；自有图标统一导出 AppIcon、文档角标、可选卷图标/安装背景；系统 Applications 图标可保留 | 实际挂载 DMG 检查图标/卷名/安装拖拽；ZIP 解压后 app 图标相同；测试旧系统图标缓存 |
| P1 | `README.md`、`docs/releases/*.md`、publish 标题模板、下载附件名 | 第一屏声明衍生来源，继承能力和新增能力分开；新 Release 用新品牌，自有功能描述与验收限制；旧版本只补充说明不篡改历史 | 逐个点击 README/Release 下载；对比 tag、应用版本、build-info 与 SHA256SUMS |
| P2 | `Package.swift`、target/scheme/目录、内部注释、Issue/PR 模板 | 内部改名仅为维护便利；保留来源；新增模板指向本仓库的支持渠道 | `swift test`、完整构建、测试路径检查；无需追求全文上游名称零出现 |

建议交付为四组可独立复核的改动：①许可证与源码分发；②身份隔离与兼容迁移；③品牌/资源替换及来源台账；④Release/CI 联动。每组由对应证据验收，全部通过后再生成新 tag。P0 项不应等到 Release 上传后补做。

## 四、原创建议与推荐文案

1. **品牌采用独立主名，Editroom 仅作来源说明。** 首选方向“帧织 / ZXQ FrameWeave”，表达“多轨素材与 AI 指令编织成片”；备选“序帧 / ZXQ Sequence”或“映轨 / ZXQ Tracklight”。这些是命名创意，未完成商标、域名、GitHub slug、应用商店重名检索；不能宣称可注册或无第三方权利风险。`Relay` 比较通用，`Editroom Relay` 仍强烈依赖上游识别，不建议作为长期独立品牌。
2. **图标做可辨认的几何标记。** 用两个错位画幅与一条时间线组成“织”或“Z”的负形；尝试深靛蓝+青绿色，避免上游的橙色奔马/胶片组合。已有黑金 ZXQ 图标可在确认权属后保留，但建议简化云雾、金属轨道和小字，让 16px/32px 下仍能辨认。统一应用图标、安装包图标、社交封面、文档图标，保留 SVG/设计源文件与授权记录。
3. **应用身份统一，升级路径保守。** 展示名可先改为 FrameWeave；新部署可用 `io.github.elij0402.FrameWeave`，MCP key 用 `zxq-frameweave`。对于已有 Relay 用户，优先保留已独立的 Bundle ID，除非有完整迁移方案。不要把原版 UTI、项目文件或 MCP 配置直接当成自己的资产接管。
4. **仓库元数据突出实际新增价值。** slug 示例 `zxq-frameweave`；描述示例：“面向 Apple silicon 的视频编辑器，新增 CC Switch 服务商接入、独立 AI 配置与可核验发行流程。基于 Editroom（MIT），独立维护。” “独立 AI 配置”只有在 MCP 共存问题修复并验证后才使用。README 用自己的真实截图和验收结果，不把上游多轨、调色、混音写成自己从零研发。
5. **Release 按‘来源—新增—验证—限制’写。** 例如“帧织 1.3.0｜CC Switch 独立入口与发布校验”。基线写上游 commit，新功能只写已经验证的内容；未来差异化路线可考虑任务开始前显示供应商/模型、编辑计划预览与确认、任务级成本记录、可审阅的剪辑变更历史。未来建议不得写进本版已完成功能。

可直接用于 README 的来源段落（确定品牌后替换）：

> 帧织（ZXQ FrameWeave）是由 Elij-0402 独立维护的 macOS 视频编辑器，基于 robbietilton/Editroom 的 MIT 授权代码开发。上游为本项目提供了主要剪辑引擎与界面基础；本分支增加 CC Switch 服务商接入、相关配置与界面改进，以及发布验证流程。本项目不是上游官方发行版。原始版权、完整许可证与第三方组件说明见 LICENSE、NOTICE 和第三方许可目录。

“不是官方发行版”是来源事实说明；不要进一步断言不存在任何合作关系，除非维护者确认。

可直接改写的 Release 模板（方括号均需发布时填实）：

```text
帧织 1.3.0｜CC Switch 独立入口与发布校验

独立维护的 Editroom 衍生版本。上游基线：v1.2.8 / afefad18…；本版源码：[实际完整 SHA]。
继承能力：多轨剪辑、调色、混音与导出。
本分支更新：CC Switch 独立入口、[实际完成并验收的身份隔离改进]、许可材料与构建来源随包提供。

支持：Apple silicon，macOS 14+；Local 功能另受系统/Apple Intelligence 条件限制。
分发：FrameWeave-macOS-arm64.dmg / .zip，SHA256SUMS.txt，build-info.json，验收证据、完整许可和 FFmpeg 对应源码包。
许可：原项目 MIT，原始版权保留；各依赖适用自己的许可证，详见随包说明。
签名/公证：[据实际填写；当前流程只有 ad-hoc 签名，无 Apple 公证]。
验证范围：[通过项目]；未覆盖：[人工交互/实际供应商/真实素材等尚未完成部分]。
升级与回退：[旧版本数据迁移、项目备份和已验证回退步骤]。
```

## 五、发布前检查清单

### 必须完成

- [ ] 保留根 MIT 全文与 Wonder Assembly LLC 版权；新增修改归属真实；没有删除 Git 作者和依赖通知。
- [ ] 安装包内离线可读取上游 MIT、完整 Sparkle 通知、TOMLKit/toml++ 通知及 FFmpeg 许可；不能只检查仓库根文件。
- [ ] FFmpeg 源码与二进制对应关系有证据，源码/补丁/构建说明可下载；Release 所有附件可获取且校验和覆盖完整。
- [ ] 对截图、图标、安装背景、社交图、设计图逐项完成素材来源台账；所有外显素材已获权利或替换。
- [ ] 新品牌完成目标市场人工商标/近似名称检索；如继续使用 Editroom 主品牌，有明确使用依据。
- [ ] 应用名、窗口、About、MCP 扩展名称、下载包名、卷名、Release 标题和仓库信息一致，未暗示上游官方发行。
- [ ] Bundle ID/fallback、缓存、恢复文件、MCP keys 与原版隔离；连接和断开本 fork 不覆盖/删除原版配置。
- [ ] 上游格式声明为兼容导入；原项目和用户文件可打开/保存；不抢原版类型所有权。
- [ ] 上游更新地址和签名未用于活动发行；更新按钮只指本 fork；依赖和署名链接仍保留。
- [ ] 最终改动合并到正确发布分支；tag、app 版本/build、build-info 的 SHA 一致；不覆盖已有 tag/资产冒充新构建。

### 验证命令与人工检查

以下命令按当前仓库命名列出；品牌迁移后先同步脚本内路径。扫描命中需要人工分类，不能以“上游名称零出现”作为合规标准。

```sh
# 对活动源码/配置/文档排查品牌、来源与命名空间，逐项分类保留或替换。
rg -n 'Editroom|editroom|robbietilton|wonderassembly|Wonder Assembly|SUFeedURL|SUPublicEDKey' \
  README.md Info.plist appcast.xml Editroom Editroom.xcodeproj scripts .github docs

# 确认上游许可未被覆盖；若另增自有版权，单独审查，不应改掉原文。
git diff upstream/main -- LICENSE

# 重建与项目既有验证；这些命令不等于已通过本次改名后的验收。
swift test
python3 -m unittest discover -s Tests/ReleaseTools -v
python3 scripts/test-magic-ui.py
bash scripts/build-relay.sh
bash scripts/verify-relay.sh

# 检查 ZIP 是否真的携带许可。还须解压核查内容，不能只匹配文件名。
unzip -l dist/Editroom-Relay-macOS-arm64.zip

# 核对 FFmpeg 自报版本、构建参数与许可证，再与归档源码比对。
Vendor/ffmpeg/ffmpeg -version
Vendor/ffmpeg/ffmpeg -buildconf
Vendor/ffmpeg/ffmpeg -L
```

- [ ] 在独立测试用户环境分别从 DMG、ZIP 安装；查看 Finder、Dock、Launchpad、About、菜单、首次启动、扩展连接列表。
- [ ] 与原版同时安装，测试项目双击、MCP 连接/断开、切换供应商、恢复文件、更新入口与回退。
- [ ] 当前构建截取 README/Release 图，检查没有原版标题、无权人物素材、API key、私人文件路径。
- [ ] 校验新的 `.app` 与 DMG 中实际图标；如设置自定义卷图标，检查 `.VolumeIcon.icns` 和相关 Finder 属性生效。
- [ ] 在 CI 增加许可证缺失、上游更新源残留和错误 MCP 身份的失败检查；保留 tag/仓库保护。
- [ ] 对修复旧 Release 的补充材料与新版本明确区分；原有 tag/校验和不静默篡改。

### 依据与证据文件

- 本仓库 [LICENSE](../../LICENSE)、[Info.plist](../../Info.plist)、[Xcode 配置](../../Editroom.xcodeproj/project.pbxproj)、[打包脚本](../../scripts/build-relay.sh)、[About/窗口代码](../../Editroom/App/EditroomApp.swift)、[MCP 配置代码](../../Editroom/MCP/AgentConnect.swift)。
- 审查快照：[上游元数据](2026-12-05/robbietilton-metadata.json)、[fork 元数据](2026-12-05/Elij-0402-metadata.json)、[上游 Release](2026-12-05/upstream-releases.json)、[fork Release](2026-12-05/fork-releases.json)、[文件树差异](2026-12-05/file-comparison.json)。
- 依赖许可依据：实际锁定的 Sparkle 2.10.1 LICENSE（含 EXTERNAL LICENSES）、TOMLKit 0.6.0 LICENSE 与 Sources/CTOML/Sources/toml.hpp；版本和 commit 在两个 Package.resolved 内。
- 官方公开依据（审查时抓取，目标地区最终由专业人员确认）：

```text
https://ffmpeg.org/legal.html
https://raw.githubusercontent.com/FFmpeg/FFmpeg/master/COPYING.LGPLv2.1
https://www.uspto.gov/trademarks/search/likelihood-confusion
```

此报告给出可执行的风险降低方案，不作无侵权保证，也不替代正式法律意见。
