# 提交全部本地改动并发布 Shark 新版本

| Field | Value |
| --- | --- |
| Status | Completed (2026-10-28 15:44) |
| Kind | Queue |

## Scope

发布版本按兼容新功能递增为 1.14.0 / build 16；沿用 GitHub tag 工作流与 npm 原生安装器分发。所有原有本地改动属于本次提交范围，不引入新发布系统、不安装到 Applications、不运行单元测试。沿用既有 CI 的 NO_SIGN=1，明确其非 Developer ID、公证状态。远端发布等待独立清单确认。

## Plan

1. `prepare-shark-1-14-0`：准备、检查、独立审查并提交现有代码及版本元数据。
2. `package-shark-1-14-0`：依赖前项源码，构建并核验 Release app、DMG 与 npm dry-run。
3. `publish-shark-1-14-0`：依赖前项产物及发布清单确认，完成 GitHub 与 npm 发布回读。
- Current artifacts: 三个子任务完成；GitHub v1.14.0 和 npm @ssbun/sharkspace@1.14.0/latest 均已核验。远端 tag 包含原发布功能与打包修复提交；DMG 摘要与此前检查的 1.14.0/build16 完全一致，npm 三文件与 tag 字节一致。
- Next action: 无；原定 1.14.0 发布已完成。后续 Sparkle 集成不属于本次发布，保留其工作区改动。
- Required input: None

## Task Summary

父任务仅协调源码准备、打包和发布三个子任务，没有独立代码或组件改动；本次恢复仅验证既有发布结果并更新生命周期记录。

## Target
- [x] T1: 当前全部本地改动经过检查并提交，敏感信息与不应发布的构建产物不进入 Git 历史
- [x] T2: 新版本的应用、包元数据与更新日志一致，构建及安装包检查通过
- [x] T3: 按项目既有发布渠道发布新版本，并核实远端版本与可下载产物

## Children

1. [准备并提交 SharkSpace 1.14.0 源码与版本元数据](prepare-shark-1-14-0.md)
2. [构建并核验 SharkSpace 1.14.0 安装包](package-shark-1-14-0.md)
3. [发布并回读验证 SharkSpace 1.14.0](publish-shark-1-14-0.md)

## Result

- T1: 原发布范围的全部可入库改动由prepare子任务提交并经R2独立审查；本次git merge-base确认3180602、c6c1825、27c7d5e、6da5a6a、012ee0c均属于远端v1.14.0历史。远端main=本地HEAD 9610942f701c6257ef91df3639ea2a2b0f195600，tag解引用323191bbe737b2df1cdd721bea3cf9030a5c1161；tag到HEAD无产品文件差异。发布树无DMG/tgz/p12/p8/build/dist/node_modules，敏感扫描继承prepare记录。本次只更新任务记录，后续Sparkle改动未提交且按已确认边界排除。
- T2: 从发布tag读取package、lock根及packages根、Xcode Debug/Release版本均1.14.0、build16，CHANGELOG含对应版本。package子任务已构建并独立审查；本次公开DMG重新下载SHA256=5d8fa5a47db2fa1bccb367a158027546edfa46ca4a95df1e1b9301662c5a5782，与此前检查1.14.0/build16产物完全一致且hdiutil verify通过。ad-hoc无公证，未重新构建或安装。
- T3: GitHub正式非草稿v1.14.0含DMG与SHA256两项可下载资产，公开摘要验证通过。npm官方registry目标版本与latest均1.14.0，tarball SHA512验证通过且三个文件与tag字节一致，安装器下载URL指向同版本GitHub产物；publish子任务已完成。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R0
- State: Current
- Reason: 父任务只协调和集成核验，无父任务交付文件修改；子任务产品与打包R2独立审查已完成，本次未引入新产品改动。
- Snapshot: integration:v1.14.0@323191bbe737b2df1cdd721bea3cf9030a5c1161;main@9610942f701c6257ef91df3639ea2a2b0f195600;dmg-sha256:5d8fa5a47db2fa1bccb367a158027546edfa46ca4a95df1e1b9301662c5a5782;npm@1.14.0
- Evidence: T1-T3版本、Git祖先与远端、公开产物摘要检查；未修改Context，只有原有两个未索引section警告，validate有效。
- Task fingerprint: 28a73ba886137c2a1cc24928641dca16fb7c1b2b6bac421f5169388ef4cedf77

## Verification

- Passed: 子任务next=null；最后再次GitHub查询保持正式v1.14.0及相同两项资产摘要，npm latest仍1.14.0；任务文件diff --check通过。未运行单元测试、未安装应用、未重复发布；工作区Sparkle及生命周期改动仍保留。
