# Shark 图标资源

应用图标使用用户提供的 `Shark.png`，保留蓝紫与青色玻璃材质、原有轮廓及透明边缘。单色标记使用用户提供的鲨鱼与波浪形状图；移除透明度不超过 16/255 的外围杂点，将剩余透明度映射至 0–255，并转换为黑色透明模板，保留眼睛、嘴和鳃的负空间。

原始素材完整保存在 `sources/shark-app-original.png` 和 `sources/shark-mark-original.png`，未修改下载目录中的文件。本次使用已有素材加工，没有图片生成提示词。

- `shark-app-1024.png`：应用图标主图，1024×1024 RGBA PNG。
- `shark-mark-1024.png`：单色透明标记主图，1024×1024 RGBA PNG。
- `shark-mark-16.png` 等：16、18、20、22、24、32、36、48、54、64 像素的小图标。
- `icon-preview.png`：应用图标与小图标在深浅背景上的预览；不是生产资源。

应用图标已写入 `Shark/Assets.xcassets/AppIcon.appiconset` 的现有 10 个槽位，覆盖 16–1024 像素。

小图标已写入 `Shark/Assets.xcassets/SharkMark.imageset`，以 18 pt 为基准，提供 1x、2x、3x PNG，并设置 `template-rendering-intent` 为 `template`。系统根据显示环境决定颜色。SwiftUI 使用：

```swift
Image("SharkMark")
    .renderingMode(.template)
```

AppKit 使用时可设置 `NSImage(named: "SharkMark")?.isTemplate = true`。

当前应用没有状态栏入口。本次只提供可复用标记资源，没有新增状态栏菜单或交互。
