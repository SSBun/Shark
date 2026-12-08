# 为单 Git 仓库条目添加标记

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-08 10:58) |
| Kind | Task |

## Scope

仅为列表条目目录本身是 Git 仓库的情况添加名称旁标记，保留选择、打开和置顶行为。不增加分支或提交状态。

## Plan

1. 复用 Folder.isGitRepository 的现有权限及 .git 文件/目录识别。
2. 添加原生分支图标，执行 Debug 构建和静态差异核对。

## Decisions

用户已确认完整 Task Target。采用系统分支符号与 primary 语义颜色，使选中状态遵循列表前景色。

## Execution Log

### 001 — 目标确认及实现

用户确认名称旁 Git 徽标及普通目录不显示的范围。现有 WorkspaceRow 同时用于 Workspaces 与 Projects；复用 Folder.isGitRepository，不搜索父级仓库。工作区已有大量未提交改动，本任务仅在原列表名称布局增加标记。

## Task Summary

**列表条目**：[Views](../../Shark/Views) 的 WorkspaceRow 名称旁新增条件性 Git 分支符号，带提示与辅助功能标签，复用已有仓库识别及权限处理。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 仅新增七行条件显示，复用现有识别方法和系统符号。 | 无已知多余抽象。 |
| Stability | A | Debug 构建成功；核对选择、打开、置顶处理均未更改。 | 未运行 GUI 和单元测试，视觉效果仅由系统语义样式支持。 |
| Completeness | A | 名称旁标记直接由目录 .git 判定驱动，普通目录返回 false。 | 未实机观察选中效果；不保证外部 Git 初始化后立即自动刷新。 |

## Target
- [x] T1: Workspaces 列表中直接对应单个 Git 仓库的条目显示 Git 徽标，普通目录不显示，保留现有选择与打开行为。

## Result

- T1: WorkspaceRow 名称旁按 Folder.isGitRepository 条件显示系统 Git 分支符号；.git 文件和目录可识别，普通目录不显示；选择与打开回调未改。Debug 构建成功，未运行 GUI 或单元测试。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 新增只读条件图标，行为与影响局限于列表展示。
- Snapshot: WorkspaceListView.swift sha256 4a1df9d4d37febe414c87f0d56cc9673972d0f21b1728b615338f99015c7ae69; Folder.swift sha256 f79f9551a29d409054801e00d7a98db4f61ccdbfb1f9663078c0212395c51015
- Evidence: /tmp/shark-git-badge-build.log:709 BUILD SUCCEEDED；已核对本任务七行增量。
- Result clarity: 已确认直接仓库条目名称旁显示标记。
- Bounded impact: 同一 WorkspaceRow 两处消费者；仅增加无交互 Image。
- Low risk: 只读已有仓库判定，不写入仓库或改变权限。
- Sufficient verification: 构建通过；逐行对照增量和既有 Folder 判定，交互回调保持原样。
- Task fingerprint: 158abb92d05396efc87b279b52f2fec396e8733ec2b5decb13164ea28360ef36

## Verification

- Passed: 最终源文件哈希与核对内容一致；Debug 构建成功；GUI 外观未直接观察，未运行单元测试。
