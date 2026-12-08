# Workspace Context

## Project Core

### Purpose
- Shark 是原生 macOS 虚拟工作区管理器，用真实目录和符号链接组织项目文件夹。（来源：`README.md`「技术细节」）

### Global Vocabulary
- Workspace 指包含项目 symlink 和 `.shark-workspace.json` metadata 的普通目录；Codex sessions 是与 workspace 关联的本地会话。（来源：`README.md`「Workspace 管理」「Codex Sessions」）

### System Map
- `Shark/SharkApp.swift` 的 `SharkApp` 提供主窗口、Settings 和 Codex session 预览窗口；主界面展示 workspace、folders 和 sessions。（来源：`Shark/SharkApp.swift` `body`；`README.md`「清晰的 macOS 界面」）

### Global Invariants
- Workspace metadata 本地存储，应用偏好使用 UserDefaults；workspace 可被终端和 IDE 作为普通目录打开。（来源：`README.md`「技术细节」「面向 Agent 工具的工作区」）

## Workspace
- `WorkspaceGitStatusStore` 按 repository path 保存会话级内存缓存；切回 workspace 时复用已成功加载的状态，只扫描缺失项，显式 local/fetch refresh 会绕过缓存，unavailable 结果不缓存。
- Folder cells 和 Workspace Git Overview 共用 `WorkspaceGitStatusStore`；folder cell 将最新已知 Git tag、working-tree 状态和 upstream 状态单行放在右侧、删除按钮左边。
- Git 状态使用 `git status --porcelain=v2 --branch` 解析 staged、modified、untracked、conflict、ahead/behind/diverged；初次只读本地 tracking refs，用户点击 `Fetch & Refresh` 才更新远端 branches/tags，并标记 Cached、Fetched 或 Fetch Failed。
- Codex session 刷新先用 SQLite thread records + JSONL delta fallback 发布 metadata，再用一次批量 `lsof` 补充 runtime；同 workspace 重刷也通过 load ID 丢弃旧结果。
- 当前 2,500+ 全局 session 数据下，metadata 约 0.16 秒、runtime 约 0.32 秒，完整刷新约 0.48 秒；行为/性能检查为 `scripts/verify-codex-session-refresh.sh`。
- Codex session 刷新性能研究记录在 `docs/research/codex-session-refresh-performance.md`；优化前主瓶颈是逐 PID 串行 `lsof`，其次是打开全部 JSONL 首行。
- Workspace 选择的稳定 ID 改变时会立即清空 Codex session 列表；后台扫描提交前会核对当前 workspace ID，避免旧结果覆盖新选择。
- Shark 是原生 macOS SwiftUI 应用；npm 包装包名为 `@ssbun/sharkspace`。
- Codex session cell 的右键 Preview 和辅助功能动作打开单个可复用的预览窗口；双击不再承担预览入口。来源：`Shark/Views/CodexSessionListView.swift` `CodexSessionRow`。
- Workspace 是真实目录、`.shark-workspace.json` 元数据和项目目录 symlink 组成的 agent/IDE 无关 virtual folder。
- 主界面同时管理 workspace folders 与匹配该 workspace 的本地 Codex sessions；支持运行态识别、恢复和 iTerm2 跳转。
- Workspace health 可检查 metadata、缺失 folder、symlink 与 Codex hooks，并执行有限修复。

## Decisions and Conventions
- GitHub tag release workflow 使用 Node 24，并通过 `npm ci --ignore-scripts` 安装构建依赖，避免 Release asset 创建前触发 npm 包面向最终用户的 DMG 下载 `postinstall`。
- Release DMG 由 `scripts/build-tool.ts` 生成到 `dist/SharkSpace-<version>_<timestamp>/`；本地与 GitHub workflow 共用该入口，release asset 固定命名为 `SharkSpace-<version>.dmg`，供 npm installer 按 package version 下载。
- npm 包只发布 `install.js` 和 README；版本化 DMG 由 GitHub Release 提供，安装脚本按 `package.json.version` 下载。

## CTX-project-ownership — Project 与虚拟工作区的文件所有权
- Scope: 项目引用与虚拟工作区的持久化、删除、重命名和目录读取边界。
- Paths: `Shark/Models/Workspace.swift`, `Shark/Utilities/WorkspaceManager.swift`, `Shark/Views/WorkspaceStore.swift`, `Shark/Views/WorkspaceListView.swift`
- Keywords: Project, WorkspaceKind, 外部目录, 删除, metadata, SourceTree
- Authority: `Shark/Models/Workspace.swift`, `Shark/Utilities/WorkspaceManager.swift`, `Shark/Views/WorkspaceStore.swift`
- Recheck: WorkspaceKind、移除/重命名入口、metadata 读写或 gitRepoPaths 改变时重新检查。

### Purpose and Boundaries
- `Workspace.kind == .project` 仅引用已有目录，不拥有其文件；`WorkspaceStore.removeWorkspace` 不删除 Project 目录，`WorkspaceManager.renameWorkspace` 只更新显示名。
- `.workspace` 使用 `.shark-workspace.json` 与 symlink；旧条目缺少 kind 时解码为 `.workspace`。Project 不读取或写入虚拟工作区 metadata，相关分支由 `WorkspaceStore` 管理。
- `WorkspaceManager.gitRepoPaths(for:)` 对 Project 检查项目目录本身；虚拟工作区则读取 metadata 中的 folders。不能把 Project 当作虚拟工作区解析。

## CTX-codex-session-visibility — 会话筛选与命令边界
- Scope: 会话 metadata/runtime 两阶段可见性、预览入口与会话操作。
- Paths: `Shark/Views/WorkspaceStore.swift`, `Shark/Views/CodexSessionListView.swift`, `Shark/Views/MainWorkspaceView.swift`, `Shark/Utilities/SettingsManager.swift`
- Keywords: subagent, 子代理, metadata, runtime, loadID, 归档, 取消归档, shell
- Authority: `Shark/Views/WorkspaceStore.swift`, `Shark/Views/CodexSessionListView.swift`, `Shark/Views/MainWorkspaceView.swift`, `Shark/Utilities/SettingsManager.swift`
- Recheck: 会话扫描/提交、筛选设置、选择生命周期或 CLI 调用路径改变时重新检查。

### Relationships
- `WorkspaceStore.loadCodexSessions` 在发布 metadata 前应用子代理过滤，再为相同可见集合补充 runtime；两次提交都核对 workspace ID 与 load ID。`MainWorkspaceView` 在应用激活或筛选设置通知时重新加载。
- `CodexSessionListView` 通过右键 Preview 和辅助功能动作触发预览；归档菜单向 `WorkspaceStore.setCodexSessions(_:archived:)` 传递明确目标状态，混合多选只处理状态需要变化的条目。垃圾桶仅处理当前可见列表的已归档项并复用永久删除确认。
- `WorkspaceStore.runCodexSessionCommand` 用登录交互式 zsh 获取用户 CLI 环境，命令参数通过位置参数传递；CLI help/构建只能证明接口与编译兼容，不能证明真实归档/删除副作用正确。

## CTX-release-delivery — 原生安装包与 npm 分发边界
- Scope: Release app、DMG、GitHub tag 工作流与 npm 下载包装包之间的一致性及签名边界。
- Paths: `scripts/build-tool.ts`, `.github/workflows/build-and-release.yml`, `install.js`, `package.json`, `Shark/Shark.entitlements`
- Keywords: DMG, NO_SIGN, ad-hoc, codesign, npm, GitHub Release, postinstall
- Authority: `scripts/build-tool.ts`, `.github/workflows/build-and-release.yml`, `install.js`, `package.json`, `Shark/Shark.entitlements`
- Recheck: 打包入口、签名参数、CI 产物命名、npm files/postinstall 或 entitlements 改变时重新检查。

### Relationships
- GitHub `v*` tag 工作流通过 `npm ci --ignore-scripts` 安装构建依赖，调用现有 build-tool，以版本化 DMG 与 SHA256 创建 Release。不能在 asset 尚未存在时执行面向用户的 postinstall。
- npm 只包含安装脚本、README 与 package.json；`install.js` 用 package version 推导对应 GitHub tag 和 DMG URL。因此 registry 发布依赖同版本公开 DMG 已就绪。
- `NO_SIGN=1` 由 `createDMG` 从原始entitlements生成临时副本，仅添加Library Validation例外，要求Xcode完整ad-hoc签名、Hardened Runtime且无启用的get-task-allow；打包检查实际签名和例外。默认身份签名构建不添加此例外。CI沿用该无证书模式，EdDSA验证更新归档但不提供Developer ID、公证或Gatekeeper信任；以`build-tool.ts`实际签名参数与产物为准。
- DMG staging 使用 `verbatimSymlinks` 保留 framework 的相对 symlink，并在复制前后严格验证签名。只验证复制前的原始 App，不能证明归档内部的 framework 可移植。
- ad-hoc 完整性通过或 Apple Development 本机验证通过，都不等于 Developer ID 身份、Gatekeeper 信任或 Apple 公证；这些是独立分发能力边界。

## CTX-sparkle-updates — Sparkle 客户端与签名 feed 边界
- Scope: 应用级更新器、菜单/设置入口、HTTPS feed、Keychain 签名和 appcast 准备。
- Paths: `Shark/Utilities/UpdateManager.swift`, `Shark/SharkApp.swift`, `Shark/Views/SettingsView.swift`, `Shark/Info.plist`, `docs/appcast.xml`, `scripts/sparkle-appcast.ts`, `Shark.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`
- Keywords: Sparkle, SPUStandardUpdaterController, SUFeedURL, SUPublicEDKey, EdDSA, Keychain, appcast, 自动更新
- Authority: `Shark/Utilities/UpdateManager.swift`, `Shark/SharkApp.swift`, `Shark/Info.plist`, `scripts/sparkle-appcast.ts`, `scripts/build-tool.ts`, `docs/sparkle-updates.md`
- Recheck: Sparkle pin、Info配置、updater生命周期、签名账号、公钥或feed发布方式改变时重新检查。

### Relationships
- `UpdateManager.shared` 长期持有标准 updater；`SharkApp` 在应用启动时实例化它，应用菜单和About设置页共用它。按钮状态通过Sparkle的KVO属性观察，自动检查沿用Sparkle自己的授权/偏好/调度，没有另一套版本比较或下载器。
- `Shark/Info.plist` 显式提供 `SUFeedURL` 和 `SUPublicEDKey`，与Xcode生成字段合并。框架依赖由SPM锁定；Info.plist被排除出同步文件夹的resource成员。
- `AppDelegate` 通过window controller所属framework bundle排除Sparkle的标准更新窗口，避免它被当作Shark主内容窗口。
- EdDSA私钥由官方工具通过登录Keychain账号 `com.csl.cool.Shark` 读取，应用仅携带公钥；公钥的权威来源是Info.plist。私钥轮换会改变既有更新信任边界，不是丢失私钥时可自动执行的恢复。
- `build-tool appcast` 先将本地DMG与同版本GitHub公开HTTPS资产比对SHA256，再调用官方generate_appcast并验证输出版本、递增整数build、长度和EdDSA签名；仅生成dist中的暂存feed，不覆盖或发布docs/appcast.xml。

### Decision and Verification Boundaries
- 本地feed XML、框架嵌入、签名或构建通过，都不能证明公开HTTPS feed已部署，也不能代替从含Sparkle基线A到后续B的真实升级。公开状态应从SUFeedURL和资产URL当次核验。
- Apple Development可用于本机验证；生产分发的证书、签名链、公证与安装权限是独立条件，标准更新器不能替代它们。
