# TapMouse · Magic Mouse 轻点单击与触摸板模式

- **轻点单击（Tap to Click）**　让苹果妙控鼠标像 Mac 触控板一样，轻点一下就能单击，连点两下就能双击，无需按下鼠标。也可以保留原来的单指滚动。
- **把鼠标当触摸板（Trackpad Mode）**　鼠标留在原地，用一根手指在鼠标表面滑动就能控制光标，抬手即停。桌面空间小也能用。

**Tap to Click & Trackpad Mode for Apple Magic Mouse on macOS.** Tap to click without pressing down, or use your Magic Mouse as a trackpad and slide one finger to move the cursor while the mouse stays still.

**[下载 Mac 版 · Download TapMouse 2.0](https://github.com/wrysdufe/TapMouse/releases/download/v2.0/TapMouse-2.0-arm64.zip)**　·　[English setup](#english)　·　[版本说明](https://github.com/wrysdufe/TapMouse/releases/tag/v2.0)　·　[反馈问题](https://github.com/wrysdufe/TapMouse/issues)

Apple Silicon · macOS 27.3+ · 中文界面 · 免费开源 · 无需联网

## 选择适合你的用法

| 你想怎么用 | 「触摸板模式」 | 移动光标 | 滚动页面 |
| --- | --- | --- | --- |
| 只想轻点单击，保留原来的滚动习惯 | 取消勾选 | 移动鼠标 | 单指滑动 |
| 桌面空间有限，想把鼠标当触摸板 | 勾选 | 单指在鼠标表面滑动 | 按住 ⌥ Option 再滑动 |

两种模式都支持轻点单击和双击。把指尖轻触鼠标前部，随即抬起即可。

## 如何开启 Magic Mouse 轻点单击

1. **安装**　[下载 ZIP](https://github.com/wrysdufe/TapMouse/releases/download/v2.0/TapMouse-2.0-arm64.zip)，解压后将「轻点鼠标.app」拖入「应用程序」。原版采用临时签名，未经 Apple 公证，macOS 可能阻止运行。也可以审阅源码后自行编译。
2. **授权**　打开应用，点击「开启辅助功能权限」。跨应用模拟点击和移动指针需要广泛的系统控制权限，请确认信任应用后再授权。如果授权后状态没有更新，从菜单栏退出应用再重新打开。
3. **测试**　把光标移到「在这里测试单击」按钮上，轻点鼠标前部。看到「单击成功」后，就可以关掉窗口。点击菜单栏的鼠标图标可调整指针速度、切换模式、暂停或退出。

## 常见问题

**滑动时光标不动？** 确认已勾选「触摸板模式」，只让一根手指接触鼠标表面。2.0 检测到第二个触点就会暂停移动，即使另一根手指只是搭在鼠标上。

**网页不能上下滚动？** 按住 Option 再滑动。想一直用单指滚动，取消勾选「触摸板模式」即可。指针移动期间，应用会短暂拦截连续滚动事件，可能影响同时使用的其他滚动设备。

**支持哪些设备？** 预编译版需要 Apple Silicon 和 macOS 27.3 或更高版本。目前只在 macOS 27.3 和一款 Magic Mouse 上实测。反馈兼容性问题时，请附上鼠标型号、macOS 版本和使用的模式。

## 从源码构建

需要 macOS 和 Xcode Command Line Tools。请在本地非云同步目录中解压源代码，在仓库根目录执行以下命令。

```sh
bash work/build.sh
open outputs/轻点鼠标.app
```

构建脚本包含 7 项轻点测试和 13 项指针测试。测试使用模拟输入，真机手感与设备兼容性需另行确认。应用依赖非公开的 MultitouchSupport 框架，仅识别设备族 0x70，系统更新可能影响兼容性。应用不包含联网或遥测代码。

## English

**[Download TapMouse 2.0 for Mac](https://github.com/wrysdufe/TapMouse/releases/download/v2.0/TapMouse-2.0-arm64.zip)** · Apple Silicon · macOS 27.3 or later · Chinese interface

TapMouse is a free, open-source macOS menu bar app for Apple Magic Mouse. It works offline and includes no telemetry.

1. Extract the ZIP and move **轻点鼠标.app** to Applications. The app is ad hoc signed and not notarized by Apple. macOS may block it. You can review the source and build locally with `bash work/build.sh` using Xcode Command Line Tools.
2. Open the app and click **开启辅助功能权限**. Grant system-wide Accessibility control only if you trust the app. Quit and reopen it if the permission status does not refresh.
3. Hover over **在这里测试单击** and tap the front of the mouse. **单击成功** confirms a click. Close the window and use the mouse icon in the menu bar to reopen settings.

| Goal | Setting |
| --- | --- |
| Tap to click and keep normal one-finger scrolling | Uncheck **触摸板模式**. Move the mouse as usual. |
| Move the cursor without moving the mouse | Check **触摸板模式**. Slide one finger and lift to stop. Hold **Option** to scroll. |

A second resting finger pauses cursor movement in v2.0. Trackpad mode can briefly suppress continuous scrolling from other devices. TapMouse uses a private macOS touch framework. Compatibility may change with macOS updates.

[MIT License](LICENSE) · Independent project, unaffiliated with Apple.
