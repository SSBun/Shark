# 使用新素材重置 Shark 图标

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-08 11:47) |
| Kind | Task |

## Scope

替换用户指定的应用图标与单色模板，保留原图；不增加状态栏入口，不发布。

## Decisions

用户已确认完整目标。使用原生透明素材，不调用图片生成。应用图标不抠图；形状图清除低透明度杂点，保留主体与负空间。

## Execution Log

### 001 — 素材处理与验证

读取应用图标 SOP，核对 Apple asset catalog 尺寸说明。应用原图 2048×2048，形状原图 1254×1254，均有 alpha。生成并查看深浅背景及 16–64 像素预览，保留现有 10 个 AppIcon 槽位和 18 pt template 三倍率。检查发现形状母版留白导致尺寸为 1168，已修正为 1024 并重生成所有派生图。25 张生产 PNG 解码通过：正方形、四角透明、主体非空；两份原图副本字节一致。Debug 构建成功，未运行单元测试或实际 Dock/状态栏 GUI 验证。

## Task Summary

**图标资源**：[Assets](../../Shark/Assets.xcassets) 更新 AppIcon 和 SharkMark 的既有 PNG，保留 template 配置和 AppIcon 引用。

**品牌素材**：[branding](../../resources/branding) 更新两个透明母版、形状尺寸集、深浅预览和说明，并保存两份未修改原图。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 沿用既有 asset catalog 和图像工具，无新增运行逻辑或依赖。 | 无已知多余结构。 |
| Stability | A | 生产 PNG 解码与构建成功，配置不变。 | 未观察真实 Dock，无法保证系统缓存立即刷新。 |
| Completeness | A | 两种图标、原图、母版、预览及引用完整。 | 状态栏仅提供可用资源，应用原本无入口；未做 GUI 验证。 |

## Target
- [x] T1: 使用用户指定的两张新素材更新 Shark macOS 应用图标和透明单色形状资源，保留原图和主体，检查尺寸、透明度、小尺寸效果、资源引用与构建。

## Result

- T1: 两张新素材已更新应用图标和透明单色模板；25 张生产 PNG 解码通过，两个母版 1024 RGBA 四角透明；原图副本字节一致，深浅预览已查看，现有资源引用保持有效，最终 Debug 构建成功。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 仅替换既有图标资源与中文说明，无行为或权限变化。
- Snapshot: branding+AppIcon+SharkMark sorted path/content SHA256 91dc564382a063154a888a443d03f91da9afbd6a9f5e6ddee8b84d1daf95e95a
- Evidence: /tmp/shark-reset-icons-build.log:122；25 PNG 解码记录；resources/branding/icon-preview.png
- Result clarity: 两张指定素材及用途已由用户确认。
- Bounded impact: 仅既有 asset catalog PNG 和品牌素材，消费者配置不变。
- Low risk: 可逆资源替换，原图保留，无代码或数据写入行为变化。
- Sufficient verification: 逐文件解码、原图字节比对、深浅小尺寸目视及 Debug 构建通过。
- Task fingerprint: 474e78e6393162b3de72642f5d948e3a88e5d49a80d7dc94d4a116f6fb5fa188

## Verification

- Passed: 最终修正母版后派生资源均重新生成，25 PNG 验证通过，最终构建 BUILD SUCCEEDED；未运行单元测试或真实 Dock GUI。
