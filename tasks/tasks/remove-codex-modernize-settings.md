# 移除 Codex 会话管理并优化原生设置界面

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-07 17:01) |
| Artifacts | [Artifacts](../artifacts/remove-codex-modernize-settings/) |
| Kind | Task |

## Target
- [x] T1: 应用不再包含 Codex 会话管理逻辑、相关界面及专用依赖。
- [x] T2: 截图所示设置面板使用兼容项目最低系统版本的原生 SwiftUI 组件，相关内容按圆角分组呈现，现有设置功能保持可用。

## Scope

移除应用内 Codex 会话管理及专用脚本；保留磁盘会话数据、现有工作区与项目管理、终端打开目录和 Sparkle 更新功能。设置页在现有 macOS 15.2 部署目标上使用原生分组表单。

## Plan

1. 清理会话模型、扫描与预览、状态、Hook 安装、专用终端行为和界面引用。
2. 将设置页按原生 Form/Section 分组，保留现有设置操作；为 Project 保留目录展示入口。
3. 构建、静态引用检查与可用的界面检查；完成自检、评估和必要独立审查。

## Decisions

用户已确认完整 Task Target。不得删除磁盘 Codex 历史数据。项目实际最低系统版本为 macOS 15.2，保留该配置。已有未提交任务资料不属于本次改动。

## Execution Log

### 001 — 范围与入口

用户确认目标后检查引用链，确认会话功能涉及主窗口、独立预览 Scene、WorkspaceStore、SettingsManager、TerminalOpener、健康检查和专用验证脚本。当前唯一应用 Scheme 为 Shark，外部包只有 Sparkle 2.10.1。

### 002 — 实现与验证

删除 12 个会话专用源码文件和 5 个专用验证脚本，移除预览 Scene、环境注入、会话状态与异步扫描、Hook 健康项、元数据字段及会话专用终端行为。保留终端打开目录所需 Apple Events 权限，并更新用途说明。主窗口右侧使用全部可用高度；Project 显示目录及 Finder/终端入口。四个设置标签统一采用 Form 和 grouped Section，保留设置绑定与原有操作。README 同步移除已撤下功能说明，历史 CHANGELOG 和研究报告保留。

Debug 构建成功，git diff --check 通过，Shark、Shark.xcodeproj、scripts、.github 无 Codex 匹配。使用 cua-driver 检查新构建窗口，主窗口已无会话面板，四个设置标签的截图显示系统圆角分组。原始数据启动的实例在既有 WorkspaceManager.refreshWorkspaces 目录读取路径阻塞，故以进程启动参数临时覆盖 settingsFolderPath 为空目录继续 GUI 检查；持久配置回读仍为 /Users/caishilin/Documents/SharkSpace。未运行单元测试，未实际增删工作区或权限，未触碰磁盘会话数据。构建保留既有并发隔离与弃用 API 警告。

## Task Summary

**Shark 应用**（[Shark](../../../Shark/)）：移除会话管理全链路与专用文件，恢复主窗口文件夹完整高度，并将设置四个标签统一为原生圆角分组表单。

**工程与脚本**（[Shark.xcodeproj](../../../Shark.xcodeproj/)、[scripts](../../../scripts/)）：更新终端自动化用途说明，删除仅服务会话功能的验证脚本。

**使用说明**（[README.md](../../../README.md)）：移除已撤下会话与 Hook 功能说明，补充原生设置分组与项目目录入口。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 删除专用功能链路，使用系统 Form/Section，无新增依赖或自绘分组框架。 | 无已知重要复杂度缺口。 |
| Stability | A | Debug 构建成功；源码与调用链核对；主窗口与四个设置标签实际截图检查。 | 未运行单元测试；未操作真实用户数据；原始目录刷新阻塞属于保留路径，未在本次修复。 |
| Completeness | A | Codex 产品代码、UI 与专用脚本清理完成；四标签原生分组和必要文档同步完成。 | 仅检查当前系统深色外观，未在最低系统版本及浅色外观运行；历史记录保留。 |

## Result

- T1: Debug 构建通过；Shark、Shark.xcodeproj、scripts、.github 中 rg -i codex 无匹配；新构建主窗口截图见 artifacts/remove-codex-modernize-settings/evidence/shark-main-updated.png；磁盘会话数据未操作。
- T2: 四标签使用 Form.formStyle(.grouped) 与 Section；Debug 构建成功，实际 GUI 切换并查看 General/Folders/Terminal/About 截图，见 artifacts/remove-codex-modernize-settings/evidence；保留设置绑定、路径操作、授权、终端选择及 Sparkle。未运行测试，未在最低系统版本或浅色外观验证。
- Review gate: Passed — 独立只读审查 round-01 无确认发现；Reviewer 无哈希工具的限制由主代理 check-evidence 当前复核补足，snapshot verified，未发生文件漂移。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 跨 Scene、状态、持久模型、终端适配器与设置界面的功能清理，需独立检查遗漏及回归。
- Snapshot: snapshot:tasks/artifacts/remove-codex-modernize-settings/evidence/d83419ef6c84b2211adb410515d4ba630b2ca4b347b63728768065cc615961a5.json#d83419ef6c84b2211adb410515d4ba630b2ca4b347b63728768065cc615961a5
- Evidence: 任务 Result T1/T2；evidence/debug-build.log 与五张窗口截图；git diff --check 与引用清理核对。
- Task fingerprint: f5926c3b281e2c1c98445b45b26aa59d8507bbbc3dc96a3f4039f15952489a6a

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/remove-codex-modernize-settings/reviews/round-01.md) | snapshot:tasks/artifacts/remove-codex-modernize-settings/evidence/d83419ef6c84b2211adb410515d4ba630b2ca4b347b63728768065cc615961a5.json#d83419ef6c84b2211adb410515d4ba630b2ca4b347b63728768065cc615961a5 | no blocking findings | 98c6d876dfa4a2486ffcbb07bd6d64366a042364f705442d5372d755754214da |

## Verification

- Passed: 审查后文件快照与注册报告 SHA 检查通过，git diff --check 通过；当前源码对应已成功 Debug 构建和主窗口/四标签 GUI 截图，未变更。无 Codex 产品源码/配置/脚本引用；未运行单测，真实数据增删/最低系统/浅色外观未验证，既有目录扫描阻塞未修改。Self Assessment 与最终观察一致。
