# 发布支持 Sparkle 2 自动更新的 Shark 新版本

| Field | Value |
| --- | --- |
| Status | Blocked (2026-10-28 17:15) |
| Artifacts | [Artifacts](../artifacts/release-sparkle2-version/) |
| Kind | Task |

## Scope

发布包含现有Sparkle 2集成的新Shark版本，使用既有EdDSA密钥，不以付费Apple账号、Developer ID或公证为前提，不使用公司签名身份。不覆盖1.14.0，不自动创建、导出或轮换密钥，保留代码签名完整性与更新验签，不关闭系统Gatekeeper。若需调整应用Library Validation/Hardened Runtime，须单独说明影响并确认；正式发布和本机安装仍需动作确认。明确未经Apple公证及首次安装限制；不运行单元测试。不自动关闭原integrate-sparkle2任务，其真实A→B验收仍独立保留。

## Plan

1. 用户已确认EdDSA发布路线，不再要求准备Developer ID。当前应用启用Hardened Runtime且未豁免Library Validation，NO_SIGN=1的ad-hoc签名与Sparkle加载存在冲突；先确认仅对无证书构建豁免Library Validation的安全边界，不关闭整个Hardened Runtime。
2. 确认后调整最小构建/打包兼容逻辑，保留完整签名校验，不只删除TeamIdentifier拒绝条件；准备新版本、完成运行加载验证、归档/EdDSA检查及R2独立审查。
3. 展示完整发布清单并获得确认后，发布不可变安装包，回读下载及签名后再部署 appcast，最后同步 npm。沿用现有应用公钥及 Keychain 账号，不导出私钥。
- Current artifacts: 用户明确回复publish后已执行清单。GitHub v1.15.0公开稳定Release成功，CI40661844472成功；最终DMG SHA256=22ffd0332aa7a264bb6bb7160463cc10188f5260ce17d9fca1d4f2ad7c858370，公开下载及版本/build/完整签名/entitlements/symlink通过。对该CI归档生成EdDSA feed，提交1157942并推main，Pages40662439172成功；无缓存公开feed与提交字节相同且sign_update --verify通过。npm正式发布返回EOTP，registry latest仍1.14.0。
- Next action: 用户完成npm OTP发布后回读1.15.0/latest与tarball内容；刷新当前快照、自检及最终R2独立审查，不重复GitHub或feed发布。远端tag指向8229bda，main1157942；未安装或做A→B升级。
- Required input: npm本次发布所需OTP，或用户在项目目录自行运行npm publish --access public --tag latest --ignore-scripts并完成终端验证。禁止保存验证码、令牌或私钥。

## 可行性评估

- [Sparkle官方文档](https://sparkle-project.org/documentation/)将Developer ID与公证列为推荐；同时明确启用Library Validation时，ad-hoc可能无法加载Sparkle，Apple Development仅用于开发，关闭Library Validation的建议仅适用于Debug。
- [Sparkle 2.10.1验证实现](https://github.com/sparkle-project/Sparkle/blob/2.10.1/Sparkle/SUUpdateValidator.m)的passesBasicUpdatePolicy与validateBundle支持EdDSA验签路径，并明确在缺少Apple证书时最低可使用ad-hoc签名；这只证明更新验证策略，不证明加载、安装或Gatekeeper放行。
- [Apple安装安全说明](https://support.apple.com/en-us/102445)明确默认检查Developer ID和公证；未知开发者应用可能需用户自行建立单应用例外，受管理设备还可能禁止。不得自动关闭Gatekeeper或批量清理quarantine来掩盖分发问题。
- 本轮仅文档/源码只读评估，无构建、安装、单元测试、密钥操作、远端发布或安全设置修改。首次含Sparkle版本必须手动安装；公开1.14.0不含Sparkle，不能直接作为自动升级基线。

## 本机账号检查

- 只读取Xcode偏好中的账号标识和Team白名单字段，并通过辅助功能读取当前账号设置页；没有读取密码、Keychain秘密或登录令牌。
- 本地缓存包含两个账号，各关联一个公司Team和一个免费Personal Team。项目Team 2795FFTPWT对应缓存中的Personal Team；缓存不能证明在线会员状态、当前角色或Developer ID签发权限。
- 再次security find-identity检查仍无Developer ID Application。公司Team存在不等于有权为Shark使用该组织身份；未切换Team、创建证书或发布。

## 指定账号在线核验

- 用户指定1150183856@qq.com。通过Xcode账号页实际从Loading teams刷新得到公司Team Beijing QiMeng Education Technology Co., Ltd.及Personal Team，不再仅依据旧缓存。
- 公司Team详情显示Developer Team、Role Admin及Certificates, Identifiers, & Profiles绿色权限状态。仅打开查看该Team，没有切换Shark项目Team。
- Manage Certificates中仅列一张Apple Development证书。展开创建菜单后，Apple Development、Apple Distribution、Mac Installer Distribution三项均enabled=false，没有Developer ID Application入口；未选择创建动作。菜单现象不能单独确定权限缺失的具体原因。
- 未创建/导出证书或私钥，未发布、构建、安装或运行测试。

## Task Summary

**打包入口**（[scripts](../../scripts/)）：为明确选择的NO_SIGN=1生成临时Library Validation例外，保留其余Hardened Runtime；检查实际ad-hoc签名、runtime和调试权限，保留nested完整性与symlink验证。安装说明改为系统单应用确认，不建议批量清理quarantine。纳入既有官方EdDSA appcast准备工具。

**版本与更新接入**（[Shark](../../Shark/)；[Xcode项目](../../Shark.xcodeproj/)；[package.json](../../package.json)）：准备1.15.0/build17，纳入既有Sparkle2.10.1、标准updater与菜单/设置入口、公钥及HTTPS feed配置；未改动业务工作区功能。

**发布说明**（[docs](../../docs/)；[README](../../README.md)；[CHANGELOG](../../CHANGELOG.md)）：明确EdDSA/ad-hoc路线、应用级例外、未经公证、首次手动安装与真实升级尚未验收；使用公开CI最终归档生成并部署1.15.0/build17的EdDSA appcast。

## Result

- 发布前T1证据：package/lock/Xcode已同步1.15.0/build17；Release编译成功。最初打包guard的正则转义错误已修复，复用相同Release产物重新打包成功。tsc --noEmit --strict及diff --check通过；尚未提交，T1未完成。
- 发布前T2证据：本地DMG SHA256=fcf01caef269822096ead3bfe3f142639355474757dc9fb19040295766454d7c；hdiutil与深度严格codesign通过。签名entitlements精确等于原始配置加批准的Library Validation例外，无get-task-allow。临时构建App启动后PID22744有SharkSpace窗口，vmmap确认Sparkle实际加载；generate_appcast及sign_update --verify通过，Keychain公钥与Info匹配。见artifact-verification.log、local-eddsa.log；远端feed和CI产物尚未发布，T2未完成。
- 发布前T3证据：npm pack/publish --dry-run --ignore-scripts通过，仅README、install.js、package.json；版本1.15.0。未正式发布。Gatekeeper观察为accepted/override=security disabled，是本机原有配置，不能当作默认系统兼容证据。未安装、未运行单元测试、未进行A→B升级；T3未完成。
- T1: 发布前fresh/read-only round-01无发现且29文件哈希复核通过；15文件源码提交8229bdada71af8d58ff413222127a80a65899a48，tag v1.15.0解引用相同SHA，远端main包含该提交。package/lock/Xcode1.15.0/build17，Release构建和TS strict、npm dry-run通过；未运行单元测试。
- T2: GitHub CI40661844472成功，公开DMG HTTP200/4343724bytes，SHA256=22ffd0332aa7a264bb6bb7160463cc10188f5260ce17d9fca1d4f2ad7c858370与asset digest及下载校验文件一致；DMG完整性、1.15.0/build17、arm64/min15.2、nested签名与源+例外entitlements一致。使用CI归档通过appcast命令签署并验签；feed提交1157942d59fc399efb1bab686762b5ffb8f262c8，Pages40662439172成功；公开HTTPS无缓存HTTP200且与docs/appcast.xml字节相同，版本/长度/URL/架构匹配，最终归档EdDSA验证通过。见remote-artifact-verification.log、published-appcast-generation.log、public-feed.xml。临时本地App窗口与Sparkle映射已验证；无公证、无默认Gatekeeper保证、未进行A→B。
- Review gate: Required — Task left In Review; rerun the applicable review after revisions
## Block

- Reason: GitHub Release与Pages appcast已成功发布并回读验证；npm publish返回EOTP，官方registry latest仍1.14.0。缺少本次发布双重认证，未重复publish；T3及整体最终审查尚未完成。
- Unblock when: 用户完成npm所需OTP或自行成功发布同一@ssbun/sharkspace@1.15.0；先回读确认版本和latest，避免重复发布，再执行最终证据审查。

## Target
- [x] T1: Sparkle 2 集成及新版本元数据通过发布检查并提交
- [x] T2: 新版本可运行并加载Sparkle，安装包与对应HTTPS appcast发布成功，EdDSA更新签名与下载产物核验通过
- [ ] T3: 项目既有 GitHub 与 npm 渠道发布一致的新版本，保留明确的签名、公证与升级验证结果

## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Stale
- Reason: 新增Sparkle发布链和ad-hoc Library Validation安全例外，涉及动态库加载与更新信任边界，需独立审查；本轮为远端发布前准备检查，远端目标显式未完成。
- Snapshot: snapshot:tasks/artifacts/release-sparkle2-version/evidence/daeb7238400385c1568c71fbaf026f9b87afd69eb7a858b96732ba95cbf95d8a.json#daeb7238400385c1568c71fbaf026f9b87afd69eb7a858b96732ba95cbf95d8a
- Evidence: Result发布前T1-T3阶段证据；artifact-verification.log、local-eddsa.log、npm dry-run及release.diff；不声称Gatekeeper默认放行或A→B已验收。
- Task fingerprint: 0f11681133afe9b1ec476a0c4bdef82fd38cde1c67e1a51fa816af7d88889341
## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/release-sparkle2-version/reviews/round-01.md) | snapshot:tasks/artifacts/release-sparkle2-version/evidence/daeb7238400385c1568c71fbaf026f9b87afd69eb7a858b96732ba95cbf95d8a.json#daeb7238400385c1568c71fbaf026f9b87afd69eb7a858b96732ba95cbf95d8a | no blocking findings | d5b1cc84ec8c86714a21ac1f9c4379a2a77636a1db7ae45ee864654e6a6a0e22 |
