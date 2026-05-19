# 图片文字搜索应用

这是一个macOS应用，使用Apple的Vision框架进行OCR文字识别，可以搜索你电脑上的图片文件，找出包含指定文字的图片。

## 功能特点

- 🔍 支持中文和英文文字识别
- 📁 可选择搜索目录，默认搜索图片文件夹
- 🖼️ 支持多种图片格式：JPG, PNG, GIF, BMP, TIFF, HEIC, WebP
- ⚡ 并发处理，快速搜索
- 📋 可直接在访达中打开或显示图片位置

## 如何在Xcode中运行

### 方法一：使用Xcode创建新项目（推荐）

1. 打开Xcode
2. 创建新项目：选择 "macOS" -> "App"
3. 项目名称：ImageTextSearch，界面选择 "SwiftUI"，语言选择 "Swift"
4. 将以下3个文件的内容复制替换到项目中：
   - `ImageTextSearchApp.swift`
   - `ContentView.swift`
   - `ImageSearchViewModel.swift`
5. 确保项目的 "Build Settings" 中设置 "Mac OS Deployment Target" 为 macOS 14.0 或更高
6. 按 Cmd+R 运行应用

### 方法二：使用Swift Package Manager

1. 在终端中进入项目目录：`cd /Users/linhongting/Documents/solo-23/ImageTextSearch`
2. 运行命令：`open Package.swift`
3. Xcode会自动打开项目
4. 选择正确的运行目标（My Mac）
5. 按 Cmd+R 运行应用

## 使用说明

1. 打开应用后，在搜索框中输入你要找的文字（如："身份证"、"房产证"、"中华人民共和国"等）
2. 点击"选择搜索目录"按钮选择要搜索的文件夹（默认是图片文件夹）
3. 可选择是否"包含子目录"
4. 点击"搜索"按钮或按回车键开始搜索
5. 搜索结果会以卡片形式显示，点击可查看详情
6. 右键点击图片卡片可快速在访达中显示或直接打开图片

## 系统要求

- macOS 14.0 (Sonoma) 或更高版本
- Xcode 15.0 或更高版本

## 技术说明

本应用使用Apple的Vision框架进行OCR文字识别，支持：
- 简体中文 (zh-Hans)
- 繁体中文 (zh-Hant)
- 英文 (en-US)

识别精度高，特别适合识别证件、文档等图片中的文字。