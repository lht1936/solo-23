# 图片文字搜索应用

这是一个macOS应用，使用Apple的Vision框架进行OCR文字识别，可以搜索你电脑上的图片文件，找出包含指定文字的图片。

## ✅ 已解决的问题

### 问题1: "Cannot index window tabs due to missing main bundle identifier"
- 已创建完整的Xcode项目结构
- 已配置 `PRODUCT_BUNDLE_IDENTIFIER = com.imagetextsearch.app`
- 直接双击 `ImageTextSearch.xcodeproj` 即可打开项目

### 问题2: 搜索进度卡在第0张 / HDR图片处理问题
**修复内容：**
- ✅ 添加了 **10秒超时机制** - 避免卡住的图片影响整个搜索
- ✅ 使用 `CGImageSource` 直接加载缩略图（最大2048像素），避免HDR处理
- ✅ 添加了 `doNotToneMap` 选项 - 禁用HDR色调映射，避免 "Missing gain map" 警告
- ✅ 优化OCR识别速度（使用fast模式）
- ✅ 添加了 **停止搜索按钮** 和 ESC快捷键
- ✅ 改进了错误日志输出
- ✅ 搜索可随时中断

## 功能特点

- 🔍 支持中文和英文文字识别
- 📁 可选择搜索目录，默认搜索图片文件夹
- 🖼️ 支持多种图片格式：JPG, PNG, GIF, BMP, TIFF, HEIC, WebP
- ⚡ 并发处理，快速搜索
- 📋 可直接在访达中打开或显示图片位置

## 如何在Xcode中运行

### 最简单的方法（已为你创建好项目）：

1. **双击打开** `ImageTextSearch.xcodeproj`（或在终端运行 `open ImageTextSearch.xcodeproj`）
2. 在Xcode左上角选择运行目标为 **"My Mac"**
3. 按 **Cmd+R** 运行应用

### 如果需要重新创建项目：

运行 `./create_project.sh` 脚本即可重新生成Xcode项目文件。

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

## 项目文件结构

```
ImageTextSearch/
├── ImageTextSearch.xcodeproj/    # Xcode项目文件（已配置Bundle Identifier）
├── ImageTextSearchApp.swift      # 应用入口
├── ContentView.swift             # 主界面UI
├── ImageSearchViewModel.swift    # 核心逻辑（OCR识别 + 搜索）
├── Info.plist                    # 应用配置
└── create_project.sh             # 项目重建脚本
```