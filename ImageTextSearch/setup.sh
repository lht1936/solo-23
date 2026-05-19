#!/bin/bash

echo "🚀 图片文字搜索应用 - 快速设置脚本"
echo ""

PROJECT_DIR="/Users/linhongting/Documents/solo-23/ImageTextSearch"
cd "$PROJECT_DIR"

echo "📁 项目文件位置: $PROJECT_DIR"
echo ""
echo "📋 项目文件列表:"
ls -la *.swift 2>/dev/null || ls -la
echo ""

echo "🔧 方法1: 使用Swift Package Manager打开项目"
echo "   运行命令: open Package.swift"
echo ""
echo "🔧 方法2: 在Xcode中创建新项目并复制文件"
echo "   1. 打开Xcode"
echo "   2. 创建新的macOS App项目 (SwiftUI)"
echo "   3. 复制以下3个文件的内容到项目中:"
echo "      - ImageTextSearchApp.swift"
echo "      - ContentView.swift"
echo "      - ImageSearchViewModel.swift"
echo ""
echo "💡 提示: 确保项目设置 macOS Deployment Target 为 14.0 或更高"
echo ""

read -p "是否现在打开 Package.swift? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    open Package.swift
    echo "✅ 已在Xcode中打开项目"
fi

echo ""
echo "🎉 完成! 按 Cmd+R 在Xcode中运行应用"