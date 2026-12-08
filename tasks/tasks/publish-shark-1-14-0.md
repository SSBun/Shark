# 发布并回读验证 SharkSpace 1.14.0

| Field | Value |
| --- | --- |
| Status | Completed (2026-10-28 15:42) |
| Artifacts | [Artifacts](../artifacts/publish-shark-1-14-0/) |
| Kind | Task |
| Parent | release-all-local-changes |

## Scope

仅对既有 SSBun/Shark main 与新 tag v1.14.0、GitHub Release 资产及 @ssbun/sharkspace@1.14.0 的 public/latest 发布；不覆盖已有tag/版本，不安装本地App，不运行单元测试。发布前等待用户独立清单确认；npm身份须有效且与包权限匹配。

## Plan

1. 补交生成中的任务/审查记录，保持全部本地改动已提交；核对GitHub身份与远端tag未占用。
2. 用户确认发布清单后推送main和新tag，让既有工作流生成Release；回读workflow、asset、下载校验和、DMG版本/签名。
3. GitHub同版本DMG可访问后核对npm登录身份/版本未占用，发布public/latest并回读registry和包内容；保持发布记录及最终集成验证。
- Current artifacts: GitHub v1.14.0 与 npm @ssbun/sharkspace@1.14.0 均已公开；恢复时 npm whoami 为 ssbun，latest 已为 1.14.0。公开下载 DMG 的 SHA256 与既有已检查产物一致且 hdiutil verify 通过；npm tarball 的 SHA512 正确，全部三个文件与发布 tag 字节一致。
- Next action: 返回父任务执行最终集成核验；不重复发布既有版本。
- Required input: None

## Task Summary

本阶段未修改代码或组件；完成既有 GitHub 发布及 npm 发布状态回读，恢复会话仅核验远端产物并更新任务记录，未再次发布。

## Target
- [x] T1: 用户确认发布清单后，推送发布代码与 v1.14.0，GitHub Release 含可下载且校验正确的 DMG 与 SHA256
- [x] T2: npm @ssbun/sharkspace@1.14.0 发布成功，registry latest 与目标版本一致

## Result

- T1: 既有发布确认及GitHub发布记录保留；本次gh release view回读正式非草稿v1.14.0、DMG与SHA256两项资产。公开重新下载DMG，SHA256=5d8fa5a47db2fa1bccb367a158027546edfa46ca4a95df1e1b9301662c5a5782，与校验文件、asset digest及此前1.14.0/build16已检查产物一致；hdiutil verify通过。远端tag解引用323191bbe737b2df1cdd721bea3cf9030a5c1161，main为9610942f701c6257ef91df3639ea2a2b0f195600。ad-hoc非Developer ID且无公证；未重复发布。
- T2: npm whoami=ssbun；官方registry version与latest均1.14.0。下载tarball并核对SHA512=7iwyZRASjo3FTPXrNhyL/b0liOYSzdEJoN9bP+yf24UlNt8IqxmbvCWcqula6VH/RFZ48XlZ0cO5DWOH6txFsw==，仅README.md、install.js、package.json，全部与v1.14.0字节一致；安装脚本指向同版本已核验GitHub DMG。不覆盖既有npm版本，未执行安装脚本。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R0
- State: Current
- Reason: 本阶段发布和回读没有改动交付文件，仅更新生命周期记录，无既有Required义务；产品修改已由前两个子任务独立审查。
- Snapshot: external:v1.14.0@323191bbe737b2df1cdd721bea3cf9030a5c1161;dmg-sha256:5d8fa5a47db2fa1bccb367a158027546edfa46ca4a95df1e1b9301662c5a5782;npm-sha512:7iwyZRASjo3FTPXrNhyL/b0liOYSzdEJoN9bP+yf24UlNt8IqxmbvCWcqula6VH/RFZ48XlZ0cO5DWOH6txFsw==
- Evidence: T1/T2公开下载、摘要与发布tag逐文件对照；原dry-run证据由package子任务保存。
- Task fingerprint: a5731ed5910f88724adb8a4979fb99a41c6e7ca79572082ebae114a80bd57561

## Verification

- Passed: 最终再次npm view目标版本、integrity、dist-tags，仍1.14.0/latest且摘要不变；GitHub公开下载、hdiutil verify和远端tag核对通过。未安装、未运行单元测试；后续Sparkle工作区改动排除在发布范围。
