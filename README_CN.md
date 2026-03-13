# SmoothTextHighlight

[English](README.md) | [中文](README_CN.md)

一个用于实现**卡拉OK式文本高亮**的 SwiftUI/UIKit 库，具有平滑圆润的段落背景和精确的单词跟踪效果。适用于阅读应用、语言学习、文本转语音界面和文本动画效果。

**关键词**：iOS 文本高亮、卡拉OK文本效果、阅读进度指示器、平滑文本动画、段落高亮、单词跟踪、SwiftUI 文本效果

![Platform](https://img.shields.io/badge/platform-iOS%2015%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9%2B-orange)
![License](https://img.shields.io/badge/license-MIT-green)

## 核心特性

- **平滑圆润高亮** - 多行段落背景无缝圆角连接
- **卡拉OK式单词跟踪** - 精确的单词级高亮跟随阅读进度
- **自适应布局** - 自动处理换行和文本重排
- **贝塞尔曲线平滑** - 使用二次曲线实现自然连接
- **完全可配置** - 自定义颜色、圆角、内边距和阅读速度
- **性能优化** - 基于 NSLayoutManager 的高效渲染

## 效果展示

<table>
  <tr>
    <td><img src="screenshots/screen1.png" width="250" alt="段落高亮与单词跟踪"></td>
    <td><img src="screenshots/screen2.png" width="250" alt="多行平滑高亮效果"></td>
  </tr>
</table>

## 核心组件

| 文件 | 作用 |
|------|------|
| `SmoothHighlightLayoutManager` | 自定义 NSLayoutManager，用于渲染平滑段落高亮 |
| `SmoothHighlightedTextView` | SwiftUI 封装，便于集成 |
| `ReadingHighlighter` | 文本解析和播放控制器，支持自动分词 |

## 安装

将 `Highlighting` 文件夹复制到你的项目中：

```
Highlighting/
├── SmoothHighlightLayoutManager.swift
├── SmoothHighlightedTextView.swift
└── ReadingHighlighter.swift
```

## 使用示例

```swift
struct ContentView: View {
    @StateObject private var highlighter: ReadingHighlighter

    init() {
        let text = "你的文本内容..."
        let attributed = NSAttributedString(string: text)
        _highlighter = StateObject(wrappedValue: ReadingHighlighter(
            text: text, attributedText: attributed
        ))
    }

    var body: some View {
        VStack {
            SmoothHighlightedTextView(
                attributedText: highlighter.attributedText,
                paragraphRange: highlighter.currentParagraphRange,
                wordRange: highlighter.currentWordRange,
                cornerRadius: 6.0,
                horizontalPadding: 6.0,
                verticalPadding: 2.0
            )

            HStack {
                Button(highlighter.isRunning ? "暂停" : "播放") {
                    highlighter.isRunning ? highlighter.stop() : highlighter.start()
                }
                Button("重置") { highlighter.reset() }
            }
        }
    }
}
```

## 配置选项

```swift
// 颜色
layoutManager.paragraphColor = UIColor(red: 0.74, green: 0.89, blue: 0.76, alpha: 1.0)
layoutManager.wordColor = UIColor(red: 0.20, green: 0.74, blue: 0.42, alpha: 1.0)

// 布局
layoutManager.cornerRadius = 6.0
layoutManager.horizontalPadding = 6.0
layoutManager.verticalPadding = 2.0

// 阅读速度（60-600 WPM）
highlighter.updateWordsPerMinute(180)

// 根据字体大小缩放高亮
let cornerRadius = fontSize * 0.21
let horizontalPadding = fontSize * 0.21
let verticalPadding = fontSize * 0.07
```

## 系统要求

- iOS 15.0+
- Swift 5.9+
- Xcode 15.0+

## 开源协议

MIT License - 详见 [LICENSE](LICENSE) 文件
