# 为 Shark 集成 Sparkle 2 自动更新

| Field | Value |
| --- | --- |
| Status | Blocked (2026-10-28 14:56) |
| Artifacts | [Artifacts](../artifacts/integrate-sparkle2/) |
| Kind | Task |

## Scope

仅macOS App的Sparkle 2标准更新能力与既有DMG/GitHub Pages发布配套；保留现有设置入口，不自建下载器/安装器。保留旧npm发布任务的未提交状态，不代为解决npm认证、不混合发布。本任务不自动创建/导出私钥、不自动公开feed或发布版本、不覆盖安装App，不运行单元测试；实际升级前另行确认安全边界。

## Plan

1. 已核实仅macOS、最低15.2、非Sandbox、现有UpdateManager为GitHub查询与网页跳转；选用兼容的稳定Sparkle2.10.1，复用Settings入口与应用生命周期。
2. SPM已固定，用户已明确授权并创建应用专用Keychain密钥，公钥已嵌入；后续仅通过官方工具读取，不再自动创建或轮换。HTTPS appcast沿用既有Pages路径，本地合法空feed已准备，尚未部署。
3. 应用启动创建标准updater，菜单与Settings共用同一实例；公钥/HTTPS feed配置完成后构建与检查，发布工具只使用官方generate_appcast签署最终字节。
4. 当前无Developer ID证书，不能宣称生产分发/公证已具备。完成无关阻塞的接入后，请求所需签名条件、feed部署及双版本发布/安装的独立授权；如不可得，保留具体阻塞和恢复条件。
5. 当前结果自检并R2 fresh/read-only审查；在授权与签名条件满足后验证A到B真实更新、签名与重复更新行为，不以构建代替端到端验收。
- Current artifacts: Sparkle2.10.1锁定文件、共享updater、菜单/About、HTTPS feed和公钥均已接入；应用专用Keychain密钥未导出。Debug及Release开发签名构建、原生菜单可用/标准错误窗口、归档签名与相对symlink、官方EdDSA签名/验签、TypeScript严格类型检查通过。证据见[归档](../artifacts/integrate-sparkle2/evidence/development-artifact.log)、[EdDSA](../artifacts/integrate-sparkle2/evidence/eddsa-verification.log)、[静态检查](../artifacts/integrate-sparkle2/evidence/static-checks.log)和[命令帮助](../artifacts/integrate-sparkle2/evidence/appcast-help.log)。完整appcast命令尚未针对新公开版本执行，A到B尚未验收。
- Next action: 用户已授权使用本机caishilin账号/Team正式发布。已打开Xcode的该账号页面，但界面实际报Failed to retrieve development teams，无法刷新Team/分发能力。项目Team2795FFTPWT的旧本地缓存标记为免费Personal Team，不能把缓存当作当前会员资格；先恢复Xcode账号连接并核实可用Team，再尝试正式归档/导出。
- Required input: 用户在本机Xcode的Apple Accounts中恢复caishilin账号登录/Team查询；正式分发需要具备Developer Program及Developer ID权限的Team。不要在聊天中提供Apple密码、私钥或登录令牌。需要新建证书或提交公证时再做动作确认。

## Task Summary

**原生客户端**（[Shark](../../Shark/)）：用应用级标准Sparkle更新器替换GitHub版本比较和下载页跳转，菜单与设置共用检查入口；显式Info配置HTTPS feed和公钥，排除Sparkle窗口对主窗口跟踪的干扰。

**Xcode依赖配置**（[Shark.xcodeproj](../../Shark.xcodeproj/)）：固定Sparkle2.10.1并保留Package.resolved，链接并嵌入framework；补充Info.plist同步目录例外和锁定文件的Git忽略规则例外。

**打包与feed工具**（[scripts](../../scripts/)）：保留framework相对symlink并在staging后校验签名，拒绝无TeamIdentifier的Sparkle归档；新增只使用专用Keychain账号、核对公开归档字节并调用官方工具的暂存appcast命令，不自动发布feed。

**更新文档与feed**（[docs](../../docs/)）：新增合法空appcast和中文接入/签名/发布/验收说明；README、Unreleased日志和Context同步当前实现与尚未完成的验收边界。

## Block

- Reason: 已按用户指定检查本机caishilin账号，Xcode实际无法获取development teams；当前无Developer ID Application身份。旧缓存中的项目Team为Personal Team，仅能作为排查线索，不能确认当前付费会员资格。未新建证书、未修改签名Team、未执行正式发布或公证；CI仍NO_SIGN=1，feed/真实升级/R2审查未完成。
- Unblock when: Xcode能够成功读取用户指定账号的Team，并核实该Team具有正式Developer ID分发能力，或恢复可用Developer ID签名身份；之后继续归档/导出及后续独立审查、发布和安装确认。EdDSA密钥保持原Keychain账号。

## Target

- [ ] T1: Shark 使用 Sparkle 2 提供手动检查与自动更新能力
- [ ] T2: HTTPS 更新源、更新包验签和现有发布流程配套配置，不绕过安全校验
- [ ] T3: 完成构建及从包含 Sparkle 的基线版本到后续版本的真实升级验收，缺少必要权限或签名条件时明确记录阻塞
