# 金句 · Jinju

[![build](https://github.com/piaomiaoguying/jinju/actions/workflows/build.yml/badge.svg)](https://github.com/piaomiaoguying/jinju/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

一个 macOS 金句展示小应用：全屏/窗口内逐字显示中文金句，配渐变文字、动态背景光晕和自动切换；点击、空格键或双击切换，`F` 进入/退出全屏。

![icon](icon.svg)

## 功能

- 随机抽取 `jinju.html` 里的金句库，逐字显示并展示作者。
- 每 30 秒自动切换；点击、空格键立即切换。
- `F` 或双击切换全屏。
- 窗口使用隐藏标题栏，适合直接当桌面展示/投屏。
- 纯本地 HTML + SwiftUI/WKWebView，无网络请求、无账号、无追踪。
- 重新构建会重新生成 `Jinju.app`，源文件和生成产物分离。

## 环境

- macOS 13+
- Xcode Command Line Tools（`swiftc`）
- 可选：`librsvg`（`rsvg-convert`，用于从 `icon.svg` 生成应用图标）

```bash
xcode-select --install
brew install librsvg
```

没有安装 `rsvg-convert` 时 `build.sh` 会跳过图标生成，应用仍可构建和运行。

## 构建与运行

```bash
git clone https://github.com/piaomiaoguying/jinju.git
cd jinju
bash build.sh
open Jinju.app
```

`build.sh` 会：

1. 用 `swiftc` 编译 `JinjuApp.swift`；
2. 生成 `Jinju.app/Contents/Info.plist`；
3. 从 `icon.svg` 生成 `AppIcon.icns`；
4. 把 `jinju.html` 复制到 app bundle。

`Jinju.app` 是构建产物，不提交到仓库。

## 自定义金句

直接编辑 `jinju.html` 里的 `quotesLibrary`：

```js
{ text: "句子内容", author: "作者" },
```

然后重新执行 `bash build.sh`。页面里的字体使用系统宋体/思源宋体回退，不依赖在线字体。

## 说明

- 应用未签名/未公证；本地构建后可直接打开，分发时请自行处理签名。
- 内置金句仅用于演示，引用内容的版权归原作者；可以自行替换为自己的金句库。
- 这是单页展示应用，不提供采集、同步或云存储。

## 测试

```bash
bash tests/test-project.sh
```

CI 在 macOS 上执行静态检查和 `bash build.sh`，验证应用可构建；实际显示效果需要在本机打开应用确认。

## License

MIT，见 [LICENSE](LICENSE)。
