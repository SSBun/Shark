# 应用更名 Shark 并统一 Seahorse 风格图标

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-07 20:29) |
| Artifacts | [Artifacts](../artifacts/rename-shark-redesign-icon/) |
| Kind | Task |

## Target
- [x] T1: 应用名称统一为 Shark，相关展示与构建产物命名保持一致。
- [x] T2: 使用用户提供的深蓝鲨鱼圆角图生成并接入 macOS 应用图标；使用右向鲨鱼剪影生成透明单色小图标资源，完成资源与构建验证。

## Scope

将当前应用展示名、菜单默认产品名、app 产物及相关 DMG 构建/安装器配置统一为 Shark。图标以用户后续明确提供的两张 PNG 为准，替换先前 Seahorse 风格生成稿。保留 Bundle ID、SharkSpace 用户数据目录和已发布 npm 包身份，不发布、不修改 Seahorse。生成可用于状态栏的小图标资源，不新增状态栏功能。

## Plan

1. 完成命名配置与安装/打包调用链同步，构建验证。
2. 以用户提供的深蓝圆角图生成现有 AppIcon 全尺寸；将右向剪影去除光晕并生成单色透明 template imageset 与可复用 PNG，不再次调用图片生成。
3. 对最终图标、构建产物及命名链路自检，按实际变更评估并完成审查。

## Decisions

用户确认完整 Task Target 后，后续明确指定两张本地 PNG 作为最终素材，取代待确认的生成稿。只对现有图像做确定性的清理、缩放与资源生成；不再请求图片生成。仅生成 macOS 应用图标及 template 小图标，保持既有 Xcode 资源格式。

## Execution Log

### 001 — 命名链路与图标初稿

将 Debug/Release 的 PRODUCT_NAME、CFBundleDisplayName、产品引用和共享 scheme 统一为 Shark；同步 build-tool、Sparkle appcast 新归档名、CI、npm 安装脚本及 README。Bundle ID、数据目录与 npm 包名保持。xcodebuild Debug 构建成功，Info.plist 的 CFBundleName、CFBundleDisplayName、CFBundleExecutable 均回读为 Shark；node --check install.js 和 git diff --check 通过。未发布、未运行单元测试。

### 002 — 用户指定最终素材

用户明确提供 Downloads 下的“极简右向鲨鱼剪影.png”和“深蓝鲨鱼圆角图标.png”，要求分别生成应用图标及状态栏等场景的小形状图标。这取代上一版生成稿的待确认选择；按现有 AppIcon 资源接入深蓝圆角图，并生成单色 template imageset。当前无状态栏 Scene，此次不新增状态栏行为。原图只读保留；原图均带 alpha，尺寸分别为 1536×1024 与 1254×1254。

使用 Seahorse 的 AppIcon 作为只读风格参考生成新初稿（此方案已被用户提供的两张素材取代，不接入）。文件位于 [.pi/generated-images 图标原图](../../../.pi/generated-images/01a24f9b-fed9-7150-9a40-f2c2e75b8b6f/ig_0d1710e04851b24d016b1694d67bb087d1a56ceab2f3c60509.png)。该初稿未清理或接入，用户后续改用自备素材，因此不再等待其确认。

### 003 — 图标资源接入与验证

以深蓝圆角图的主要不透明连通区域限定 alpha，保留相邻抗锯齿边缘，清除外部零散像素；保持原画比例缩放为 1024×1024 主图，并覆盖现有 AppIcon 10 个槽位。剪影以原图 alpha 去除低透明度光晕，提取主体、居中留边，生成纯黑 RGBA 的 SharkMark template imageset（18/36/54 像素），同时提供 16–64 像素独立 PNG 与 1024 主图。resources/branding 包含预览与中文用法说明；已实际查看深浅背景、16–32 像素预览。

检查各槽位尺寸、RGBA、透明四角、非空 alpha 和 template 属性均通过。xcodebuild Debug 成功；Info.plist 回读名称/显示名为 Shark、Bundle ID 保持 com.csl.cool.Shark、图标为 AppIcon。assetutil 确认构建 Assets.car 包含 AppIcon 全尺寸以及 SharkMark 18/36 像素 template 资源（macOS 不消费 3x）。npm 安装器优先新 DMG 名，404 时兼容历史 SharkSpace DMG；未发布、未实际下载/安装、未运行单测。

## Task Summary

**应用资源**（[Assets.xcassets](../../../Shark/Assets.xcassets/)）：接入用户提供的深蓝图标，并新增 SharkMark 单色 template 图片集。

**品牌素材**（[resources/branding](../../../resources/branding/)）：保存应用图标与单色标记主图、小尺寸 PNG、深浅背景预览及使用说明。

**命名与打包**（[Shark.xcodeproj](../../../Shark.xcodeproj/)、[scripts](../../../scripts/)、[install.js](../../../install.js)、[CI](../../../.github/workflows/)）：统一 Shark 产品名与后续 DMG 命名，保持 Bundle ID、数据目录、npm 包身份和历史安装包兼容。

**使用说明**（[README.md](../../../README.md)）：同步 Shark 应用名与新旧安装包命名说明。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 沿用 AppIcon 及原生 template imageset，只做确定性缩放和 alpha 清理，未新增应用功能或依赖。 | 图像处理使用临时 Pillow 环境，应用没有新运行依赖。 |
| Stability | A | Debug 构建通过；各资源尺寸/透明度检查与编译后 Assets.car 核对通过；安装器保留历史文件名回退。 | 未执行真实远端安装/升级，也未在 Dock/状态栏实际观察；本次未新增状态栏入口。 |
| Completeness | A | 用户指定两张图已生成应用全尺寸与小标记资源；名称/图标配置及可复用文件齐全。 | 只验证本机构建，未运行单元测试或发布验证；无状态栏功能交付承诺。 |

## Result

- T1: 新构建 Shark.app 的 CFBundleName/DisplayName/Executable 为 Shark，Bundle ID 保持 com.csl.cool.Shark；共享 Scheme、产品名、DMG 构建/CI/安装器同步，安装器 404 回退历史名；node --check 与 git diff --check 通过，未发布。
- T2: 已按用户最终提供两张 PNG 接入 10 槽 AppIcon 与 SharkMark 18/36/54 template；resources/branding 提供主图、小尺寸与已查看的深浅背景预览。尺寸/RGBA/透明四角/纯黑标记检查通过；Debug 构建成功，compiled-assets.json 证明打包 AppIcon 及 macOS 1x/2x template。未新增状态栏入口、未运行单测或真实发布。
- Review gate: Passed — 独立只读 round-01 无确认发现；主代理 check-evidence 已验证完整快照和 Git 身份，补足 Reviewer 工具不可重算哈希的限制。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 图标资源更新伴随跨工程/打包/安装器的产品改名，需独立核对兼容边界与资源消费。
- Snapshot: snapshot:tasks/artifacts/rename-shark-redesign-icon/evidence/b44a16af8397fcd5792824c57dc03d1e34b5d768132d78243e91f3e869852587.json#b44a16af8397fcd5792824c57dc03d1e34b5d768132d78243e91f3e869852587
- Evidence: Result T1/T2、evidence/debug-build.log、compiled-assets.json、resources/branding/icon-preview.png，尺寸/alpha核对与 Info.plist 回读。
- Task fingerprint: 475a5daff1e3ad79cb1c840ae6623f80667fbca92aabb1c7cd3828fd047e5083

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/rename-shark-redesign-icon/reviews/round-01.md) | snapshot:tasks/artifacts/rename-shark-redesign-icon/evidence/b44a16af8397fcd5792824c57dc03d1e34b5d768132d78243e91f3e869852587.json#b44a16af8397fcd5792824c57dc03d1e34b5d768132d78243e91f3e869852587 | no blocking findings | 0371debab57c76e4a2d5436156dabffa86e2bf3f8efab0622d2ae7b48c43b983 |

## Verification

- Passed: 审查后 snapshot 与注册审查报告哈希核对通过，无交付漂移；install.js 语法和 git diff --check 通过。此前 Debug 成功、Info.plist 名称与标识、编译资源 template、PNG 尺寸/透明度及预览均对应当前内容。Self Assessment 与最终观察一致；未单测、未发布、未实测 Dock/状态栏/远端安装/升级。
