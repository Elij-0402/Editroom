# ZXQ Cut 素材来源与视觉规范

日期：2026-12-05。新主名由维护者选定为 **ZXQ Cut**；以 ZXQ 延续个人标识，以 Cut 说明剪辑用途。精确名称初搜未发现直接同名不能替代商标清算；上线前需人工检查相关地区、近似拼写、读音及图形标志。

## 本次原创资产

视觉概念为「交错的剪辑轨道」：深海绿的圆角方形中，两段浅纸色轨道留出缺口，莓紫和灰薄荷色条带交错形成剪接关系。避免以奔马、放射星形或第三方标志作为识别符号。标志不是对上游图标的描摹或滤镜变体。

| 资产 | 路径 | 来源与用途 |
|---|---|---|
| 可编辑标志 | `design/brand/icon.svg` | 本项目路径坐标构造，SVG 与 Swift 使用相同几何；后续可继续人工精修 |
| 应用图标全尺寸 | `Editroom/Assets.xcassets/AppIcon.appiconset/*.png` | `scripts/make-brand.swift` 独立生成；AppIcon.icns 由 Xcode 编译，用于 Finder、Dock、安装拖拽图标 |
| 仓库展示图标 | `docs/brand/icon.png` | 同源 1024×1024 PNG，用于 README；GitHub 仓库本身没有单独的公开头像字段 |
| 社交预览 | `docs/brand/social-preview.png` | 同源 1280×640 PNG，配「Give every frame its place.」；GitHub Settings 中的上传需单独完成 |
| 实际编辑界面 | `docs/brand/editor.png` | 隔离的原生应用真实渲染；界面继承上游，示例媒体为本项目生成的 Time Study 几何静帧；不称为全原创 UI |
| 安装卷图标 | DMG 根 `.VolumeIcon.icns` | 从同次构建的 AppIcon.icns 复制，使用同一品牌；DMG 不使用上游背景 |
| 示例媒体 | `build/brand-media/Study-*.png` | 同一 Swift 脚本的几何构图，无人物、外部摄影、配乐或商标；不作为运行时依赖 |

新增资产按仓库 MIT 条款提供。没有引入外部图像或字体文件；文字使用 macOS 系统字体渲染。保留脚本、SVG 与 Git 修改记录作为创作来源，不能把来源记录等同于对所有在先作品的权利保证。

再生成全部品牌资产：`swift scripts/make-brand.swift .`。验收只生成临时媒体：`swift scripts/make-brand.swift . --demo-only`，不会重写已审核的图标。截图通过 `python3 scripts/test-magic-ui.py` 生成，再经人工检查复制到文档目录。

## 上游内容与保留边界

- `Editroom/Resources/Base.mp4`：引擎底片，保留文件及哈希，不作宣传展示。
- `docs/upstream-reference/design/*`：上游设计历史移入标注清晰的参考目录；不参与打包，不作为 ZXQ Cut 宣传稿。
- `scripts/dmg/background*.png`：旧版未使用的上游背景已从当前文件树移除，Git 历史仍可追溯；此操作属于独立品牌整理，不把过去的闲置文件描述为已侵权安装包。
- 旧 README 第三方画面截图及前一版权属材料不完整的图标，从当前品牌入口移除，由本次可追溯素材替代。
- 无独立启动图资源。启动窗口使用应用内组件；无需为了清理品牌增加占用启动流程的宣传画面。

## 创作边界

可采用清晰表达、克制交互、对创作者保留控制权等通用设计原则。此次素材不使用 Anthropic / Claude 的名称、标志、星形符号或品牌版式作产品身份，也不宣称其参与、批准或背书。集成界面的第三方名称仅用于准确说明连接对象。

后续优先制作自己的剪辑示例与工作流程说明：展示 CC Switch 切换和可撤销编辑结果；描述已实现的差异，保留上游归属。
