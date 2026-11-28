#!/bin/bash
# 金句 HTML 打包为 macOS 应用脚本
#
# 使用方法: bash build.sh
# 前置条件: macOS 自带 swiftc，无需额外安装
#
# 打包原理:
#   1. 用 Swift 编写一个 SwiftUI + WKWebView 包装器，加载 bundle 内的 HTML
#   2. swiftc 编译为原生可执行文件
#   3. 组装 .app bundle（Info.plist + 可执行文件 + HTML资源）
#
# 目录结构:
#   Jinju.app/
#     Contents/
#       Info.plist              ← 应用元数据
#       MacOS/Jinju             ← 编译后的 Swift 可执行文件
#       Resources/jinju.html    ← HTML 页面副本（独立于源文件）
#       Resources/AppIcon.icns  ← 应用图标

set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="Jinju"
APP_DIR="$PROJECT_DIR/$APP_NAME.app"
HTML_SOURCE="$PROJECT_DIR/jinju.html"
SWIFT_SOURCE="$PROJECT_DIR/JinjuApp.swift"
ICON_SVG="$PROJECT_DIR/icon.svg"

# ---- 1. 检查 HTML 源文件 ----
if [ ! -f "$HTML_SOURCE" ]; then
    echo "错误: 找不到 $HTML_SOURCE"
    exit 1
fi

# ---- 2. 生成 Swift 包装器源码（如果不存在） ----
if [ ! -f "$SWIFT_SOURCE" ]; then
cat > "$SWIFT_SOURCE" << 'SWIFT_EOF'
import SwiftUI
import WebKit

struct WebView: NSViewRepresentable {
    let htmlURL: URL

    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.preferences.setValue(true, forKey: "developerExtrasEnabled")
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.setValue(false, forKey: "drawsBackground")
        webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}
}

@main
struct JinjuApp: App {
    var body: some Scene {
        WindowGroup {
            if let url = Bundle.main.url(forResource: "jinju", withExtension: "html") {
                WebView(htmlURL: url)
            }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 1000, height: 700)
        .windowToolbarStyle(.unified(showsTitle: false))
    }

    init() {
        NSWindow.allowsAutomaticWindowTabbing = false
    }
}
SWIFT_EOF
fi

# ---- 3. 清理旧的 .app 并创建目录结构 ----
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

# ---- 4. 编译 Swift 源码 ----
echo "正在编译..."
swiftc "$SWIFT_SOURCE" \
    -o "$APP_DIR/Contents/MacOS/$APP_NAME" \
    -framework SwiftUI \
    -framework WebKit \
    -parse-as-library

# ---- 5. 写入 Info.plist ----
cat > "$APP_DIR/Contents/Info.plist" << 'PLIST_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>Jinju</string>
    <key>CFBundleIdentifier</key>
    <string>com.jinju.app</string>
    <key>CFBundleName</key>
    <string>金句</string>
    <key>CFBundleDisplayName</key>
    <string>金句</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticTermination</key>
    <true/>
    <key>NSSupportsSuddenTermination</key>
    <true/>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
</dict>
</plist>
PLIST_EOF

# ---- 6. 生成图标 ----
if [ -f "$ICON_SVG" ]; then
    echo "正在生成图标..."
    ICONSET_DIR=$(mktemp -d)/icon.iconset
    mkdir -p "$ICONSET_DIR"
    for size in 16 32 64 128 256 512; do
        rsvg-convert -w $size -h $size "$ICON_SVG" -o "$ICONSET_DIR/icon_${size}x${size}.png"
    done
    for size in 16 32 64 128 256; do
        rsvg-convert -w $((size*2)) -h $((size*2)) "$ICON_SVG" -o "$ICONSET_DIR/icon_${size}x${size}@2x.png"
    done
    iconutil -c icns "$ICONSET_DIR" -o "$APP_DIR/Contents/Resources/AppIcon.icns"
    rm -rf "$ICONSET_DIR"
else
    echo "警告: 找不到 $ICON_SVG，跳过图标生成"
fi

# ---- 7. 复制 HTML 到 Resources ----
cp "$HTML_SOURCE" "$APP_DIR/Contents/Resources/jinju.html"

echo "打包完成: $APP_DIR"
