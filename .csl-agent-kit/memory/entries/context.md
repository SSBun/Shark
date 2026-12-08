---
title: 项目基础信息
summary: Shark 的定位、工作区结构、本地数据约定、部署环境、界面组成与品牌资源入口。
---

- [2026-12-07] Shark 是 macOS 虚拟工作区管理器，通过真实目录和符号链接组织多个项目或组件文件夹，供终端及 Agent 工具作为普通目录打开；也支持直接引用已有目录的 Project。工作区 metadata 保存在 `.shark-workspace.json`。
- [2026-12-07] 会话代码检查报告 Shark 的部署目标为 macOS 15.2；本批记忆维护未独立核验 Xcode 配置。
- [2026-12-07] 最终交付报告称 Shark 已移除 Codex 会话列表、预览窗口、后台扫描、恢复与归档操作、Hook 安装、相关设置和专用脚本，主窗口右侧由文件夹区域占用；该功能下线未删除本机 Codex 历史会话数据。四个设置标签页统一使用 SwiftUI `Form`、`Section` 和 `.formStyle(.grouped)`，采用系统圆角、间距和分隔样式并保留原有设置操作。本批记忆维护未独立核验实现。
- [2026-12-07] 改名及独立静态审查报告称产品为 `Shark.app`，Xcode 共享 Scheme、菜单、DMG、构建脚本及 CI 命名链路使用 Shark，Debug 构建日志成功；Bundle ID 保留 `com.csl.cool.Shark`，npm 包保留 `@ssbun/sharkspace`，SettingsManager 默认数据目录仍为 Documents 下的 `SharkSpace`，已保存路径与 UserDefaults 键保留。新归档名为 `Shark-${version}.dmg`，npm 安装器仅在新名称请求返回 404 时回退历史 `SharkSpace-${version}.dmg`，随后检查响应状态；历史发布 feed 未改写。品牌改名不代表存储路径、标识符或包名同步更名；本批未独立核验，审查也未实际安装或升级。
- [2026-12-08] 最新图标交付报告称 `AppIcon` 已改用 `/Users/caishilin/Downloads/Shark.png`，保留配色、材质及透明轮廓，更新全部10个尺寸槽位；`SharkMark` 改用 `/Users/caishilin/Downloads/ChatGPT 图像 2026年12月8日 10_52_51-1.png`，清理低透明度杂点，保留鲨鱼、波浪及眼睛、嘴、鳃细节，更新1x/2x/3x透明单色 template，可通过 `Image("SharkMark").renderingMode(.template)` 使用。原图完整保存在 `resources/branding/sources`，深浅背景预览为 `resources/branding/icon-preview.png`；此前独立 PNG 入口在 `resources/branding`，含1024像素主图及16–64像素小图标。报告两个母版均为1024×1024 RGBA PNG且四角透明，25张生产PNG解码检查及Debug构建通过，未运行单元测试、未实际验证Dock。当前应用无状态栏入口，此次仅替换资源，未新增状态栏功能或发布；本批未独立核验图像、资源接线或构建。
- [2026-12-07] 图标独立审查报告称 SharkMark 以 18 pt 为基准，imageset 配有 1x/2x/3x 并声明 `template-rendering-intent: template`；编译资源清单包含 macOS 18/36 像素的 1x/2x template，3x 为通用备用，其未出现在 macOS 编译清单不构成缺陷。此为配置及现有编译清单检查结论，不证明真实菜单栏效果；本批未独立复验。
