# Changelog

记录面向用户的重要变更。

## [Unreleased]

## [1.16.0] - 2026-12-08

### Added
- 工作区列表为 Git 仓库显示小型 Git 徽标，支持普通仓库与 Git worktree。

### Changed
- 应用名称和安装产物统一为 Shark，更新应用图标与单色形状资源。
- 设置界面改用原生圆角分组，保留工作区、文件夹和终端设置。
- 保留原 Bundle ID、用户数据位置及 macOS 15.2 最低支持版本。

### Removed
- 移除 Codex 会话管理界面、入口和专用依赖；不删除磁盘上的 Codex 历史会话。

### Notes
- 本次包使用 ad-hoc 代码签名与 Sparkle EdDSA 更新签名，没有 Developer ID 分发身份，未经 Apple 公证。首次安装可能被 Gatekeeper 阻止。
- 本次未运行测试套件；真实 Sparkle 客户端升级未验证。

## [1.15.0] - 2026-10-28

### Added
- 接入 Sparkle 2 标准更新器，应用菜单与设置共用检查入口，更新下载、验签、安装与重启交给框架处理。
- 增加已发布 DMG 的 EdDSA appcast 准备命令，校验公开归档字节、公钥、版本/build、长度和签名后仅生成暂存 feed。

### Changed
- Sparkle framework 打包保留相对 symlink，并在复制前后校验代码签名完整性。
- 无证书发布使用 ad-hoc 代码签名及 EdDSA 更新包签名，仅对此构建豁免 Library Validation，保留 Hardened Runtime 其余保护；此包没有 Developer ID 身份，也未经 Apple 公证。
- 1.14.0 不含 Sparkle，首次需要手动安装新版本；首次安装可能被 Gatekeeper 阻止。真实双版本升级尚未验收，不能把构建或归档验签通过当作端到端升级成功。

## [1.14.0] - 2026-10-27

### Added
- 新增 Projects 分组，可直接添加已有项目目录并查看关联的 Codex 会话，无需创建虚拟工作区。
- 新增隐藏子代理会话设置，默认开启；应用重新激活时刷新会话。
- 支持取消归档，以及经确认后批量清理当前列表中的已归档会话。

### Changed
- 会话列表展示消息摘要，来源、模型与目录信息移至悬浮提示。
- 会话预览改为右键菜单入口，保留辅助功能操作。

### Fixed
- 修复 Open in Fork 依赖 GUI 环境中的 shell PATH，导致点击无响应的问题；打开失败时显示错误。
- 移除 Project 条目时仅移除引用，不删除原始项目目录；项目重命名只更改显示名。
- 子代理过滤在 metadata 与 runtime 两阶段保持一致，避免初次加载时短暂显示隐藏项。
- Codex 会话操作使用登录 shell 查找 CLI，并在命令失败时提示错误。
- 修复无证书 CI 构建的 App bundle 签名不完整问题，打包前强制验证完整性；该模式仍非 Developer ID 签名，未做 Apple 公证。

## [1.13.0] - 2026-07-16

### Added
- 新增 Workspace Git Overview，集中展示每个 repository 的最新 tag、working tree 和 upstream 状态。
- Folder cell 新增关键 Git 状态摘要，并支持在 workspace 切换时复用会话缓存。
- 双击 Codex session 可打开内容预览，通过首条用户消息和最近对话确认目标 session。

### Changed
- Codex session 刷新改为 SQLite-first metadata 与批量 runtime 查询，显著降低大型历史记录下的等待时间。
- npm 安装器改为从 GitHub Release 下载与 package version 对应的 DMG。

## [1.12.1] - 2026-06-27

### Fixed
- 修复工作区箭头在默认终端设置为 iTerm2 时仍回退打开 Terminal 的问题。

## [1.12.0] - 2026-06-27

### Added
- Codex sessions 多选 resume 时，iTerm2 可在同一个 tab 中使用 split panes 打开多个 session。
- Settings > Terminal 新增 Codex resume split 开关和布局选择。

## [1.11.0] - 2026-06-25

### Added
- Codex sessions 现在按 Last 8 Hours、Last 2 Days、Last Week、Older 分组显示 active sessions。
- Workspace 右键菜单新增 `Check Health...`，可检查 workspace directory、metadata、linked folders、symlinks、unexpected symlinks 和 Codex hooks 状态。
- Workspace Health 面板新增 `Recreate Symlinks` 和 `Remove Missing Links` 修复动作。
- Codex hook helper 写入 runtime snapshot 时使用唯一临时文件名，避免并发事件互相覆盖临时文件。

### Changed
- 更新 README，使其匹配当前 virtual folder、Codex sessions、Codex hooks 和 workspace health 功能。

## [1.10.0] - 2026-06-18

### Added
- 新增 Codex Sessions 面板，按当前 workspace 展示相关 Codex 会话。
- 支持 Codex session 多选、归档、删除、复制 ID、复制路径和在终端恢复。
- 支持检测 Codex CLI session 是否正在终端运行，并跳转到对应 iTerm2 session。
- 新增 Codex hooks 安装入口，用于捕获稳定的终端 session 标识。
- 支持为 Codex session 设置 Shark 内部显示名，并保存到 workspace 的 `.shark-workspace.json`。

### Changed
- 移除 Cursor workspace 类型和旧 workspace 文件管理流程。
- 只保留 virtual folder workspace：真实目录 + metadata + symlink。
- Workspace 打开行为改为打开虚拟工作区目录。

## [1.9.0] - 2026-06-04

### Added
- Workspace grouping: same-name cursor + claude workspaces shown under shared section header
- TypeScript build-tool (`scripts/build-tool.ts`) replacing shell script for DMG creation and npm publishing
- `build-tool publish <version>` command — bumps version, creates DMG, publishes to npm
- `build-tool create-dmg [version]` command — build + DMG packaging with spinner UI

### Changed
- `scripts/create-dmg.sh` replaced by `scripts/build-tool.ts` (uses commander + @clack/prompts)
- Workspace list groups workspaces by name instead of flat list under "Pinned"/"Workspaces" sections
- Build output is now silent, only showing errors on failure

### Added
- Pin workspaces to top of list with context menu toggle
- Drag-and-drop reordering within pinned and unpinned sections
- Orange pin indicator icon on pinned workspace rows
- Sort order persists across app restarts

## [1.7.0] - 2026-05-16

### Added
- "Open In Fork Workspace" context menu for workspace cells — finds or creates a named Fork workspace with all git repos as tabs
- Shared `gitRepoPaths(for:)` helper on WorkspaceManager for both Cursor and Claude workspace types

### Changed
- Disabled App Sandbox for full filesystem and AppleScript access
- Simplified ForkOpener to resolve `fork` CLI via PATH

## [1.6.0] - 2026-05-14

### Added
- Duplicate workspace via context menu: Cursor → Claude or Claude → Cursor

## [1.5.1] - 2026-05-11

### Fixed
- Symlink removal failure when symlink points to a directory (caused "file already exists" error when saving Claude Code workspaces)
- Added debug logging to SymlinkManager and workspace save flow

## [1.5.0] - 2026-05-11

### Added
- Support for multiple components search paths with add/remove UI
- Legacy single-path auto-migration to array format

### Fixed
- DMG creation failure from duplicate Applications symlink
- Stale rw.* temp files not cleaned up after DMG creation

## [1.4.0] - 2026-05-10

### Added
- Claude Code workspace support with symlink-based folders

## [1.3.2] - 2026-04-07

### Added
- Developing Dependencies section with git branch display

## [1.3.1] - 2026-04-07

### Added
- Developing Dependencies section

## [1.3.0] - 2026-04-01

### Added
- Venomfiles dependency checker for project components
- Multi-IDE support for opening workspaces and jumping to dependency repositories
- Edit button to open dependency source file in default editor

### Changed
- Removed Zed from IDE selector due to lack of legacy workspace-file support

## [1.2.1] - 2026-03-26

### Changed
- Internal version bump

## [1.2.0] - 2026-03-12

### Added
- Drag-and-drop support for folders
- Updated app icon
- Jekyll website for Shark

### Fixed
- Robust DMG URL extraction with GitHub API, redirect, and HTML scraping fallbacks

## [1.1.4] - 2026-03-06

### Added
- One-command installation script (`install_latest.sh`)
- Renamed Advanced tab to About

### Fixed
- `hdiutil` detach handling for volume names with spaces
- Cache refresh and correct detach on DMG install
- Use `github.com` raw URL instead of `raw.githubusercontent.com`

### Changed
- Download DMG to Downloads folder and open it instead of auto-installing

## [1.1.3] - 2026-03-06

### Added
- Update checker with GitHub Releases API

## [1.1.2] - 2026-03-06

### Added
- Multi-select support and context menus for folders
- Open in SourceTree option in context menus
- SourceTree app icon for SourceTree menu items
- INSTALL.md included in DMG with `xattr` instructions

### Changed
- Reorganized folder and workspace context menu sections

## [1.1.1] - 2026-03-04

### Added
- Git branch/tag badges for folder rows

### Changed
- Refactored Log utility to use static methods with `LogCategory`

## [1.1.0] - 2026-01-29

### Added
- Xcode project support
- Improved sandbox permission handling

## [1.0.3] - 2026-01-29

### Added
- Components search path and component selector
- Click component list cell to toggle selection

### Fixed
- Sync workspace file name with list name on rename
- Handle security-scoped bookmarks for custom storage path
- Refresh workspace list after changing storage path

## [1.0.2] - 2025-11-12

### Added
- Git repository detection
- Fork integration

## [1.0.1] - 2025-11-12

### Fixed
- Window management bugs
- File dialog issues

## [1.0.0] - 2025-11-12

### Added
- Inline rename functionality for workspaces
- Gatekeeper bypass instructions
- Open button for workspace rows
- README with screenshots
