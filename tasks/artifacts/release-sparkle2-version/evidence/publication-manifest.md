# Shark 1.15.0 远端发布清单

## 对象

- 现有版本：1.14.0/build16；目标：1.15.0/build17。
- 源码提交：8229bdada71af8d58ff413222127a80a65899a48。
- 提交说明：`feat: release SharkSpace 1.15.0 with Sparkle EdDSA updates`。
- GitHub公开仓库：SSBun/Shark；origin：`git@github.com:SSBun/Shark.git`；分支：main；身份：SSBun。
- 新annotated tag：v1.15.0，指向上述提交；不覆盖旧tag或版本。
- npm：@ssbun/sharkspace@1.15.0；public/latest；身份：ssbun；包仅包含README.md、install.js、package.json，不内嵌DMG。
- 应用：arm64，最低macOS15.2；ad-hoc代码签名、应用级Library Validation例外、其余Hardened Runtime保留；EdDSA签署最终归档，无Developer ID、无Apple公证。不修改系统Gatekeeper。

## 提交中的文件

- .gitignore
- CHANGELOG.md
- README.md
- Shark.xcodeproj/project.pbxproj
- Shark.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved
- Shark/Info.plist
- Shark/SharkApp.swift
- Shark/Utilities/UpdateManager.swift
- Shark/Views/SettingsView.swift
- docs/appcast.xml（当前仅合法空channel）
- docs/sparkle-updates.md
- package.json
- package-lock.json
- scripts/build-tool.ts
- scripts/sparkle-appcast.ts

以上路径均相对于Shark仓库。任务生命周期和旧任务未提交记录不混入此源码提交。

## 发布动作与顺序

遵循github-release-sparkle-macos的资产先于feed原则，复用本项目tag CI自动创建Release，不同时执行第二套gh release create，以免重复创建或替换资产。

1. `git tag -a v1.15.0 8229bdada71af8d58ff413222127a80a65899a48 -m "SharkSpace 1.15.0"`。
2. `git push origin refs/tags/v1.15.0`。既有Build and Release工作流构建并创建公开稳定Release，上传SharkSpace-1.15.0.dmg和同名.sha256。
3. 下载公开CI最终资产，核实版本/build、架构、完整性、签名配置、字节数及SHA256；任何失败停止下游。CI重新构建的摘要事前未知，不能用本地摘要或签名代替。
4. 对下载且核验一致的最终DMG运行既有appcast命令，使用原Keychain账号com.csl.cool.Shark签署；不导出密钥。复核版本17、URL、长度、签名后更新docs/appcast.xml，提交说明拟为`chore: publish Sparkle appcast for 1.15.0`。
5. `git push origin main`，触发Pages。公开无缓存回读https://ssbun.github.io/Shark/appcast.xml；确保指向https://github.com/SSBun/Shark/releases/download/v1.15.0/SharkSpace-1.15.0.dmg并通过最终字节EdDSA验签。
6. `npm publish --access public --tag latest --ignore-scripts`；回读版本、dist-tags、tarball摘要及包内容。不重复发布已有版本；如需OTP，停在认证边界。
7. 刷新最终远端证据与独立审查，不将本地准备审查当成整体完成。

## 已有本地证据与限制

本地DMG SHA256：fcf01caef269822096ead3bfe3f142639355474757dc9fb19040295766454d7c，仅作为预发布验证，不约束CI重新构建后的合法摘要。

本地Release启动、Sparkle加载、DMG及nested代码签名、EdDSA签名/验签、TS严格类型检查和npm dry-run通过，独立准备审查无发现。Gatekeeper现状为security disabled，Agent没有改变它，因此不能证明默认系统允许首次打开。1.14.0不含Sparkle，首次需用户手动安装。未进行真实A→B升级、安装到Applications或单元测试。此次确认不授权这些动作。
