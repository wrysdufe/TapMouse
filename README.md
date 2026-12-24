# TapMouse · 轻点鼠标

把手指轻放在 Magic Mouse 前部再抬起，就能单击。打开触摸板模式后，鼠标可以留在原地，用一根手指滑动来移动指针。

**[下载 TapMouse 2.0 · Apple Silicon](https://github.com/wrysdufe/TapMouse/releases/download/v2.0/TapMouse-2.0-arm64.zip)**　|　[版本说明](https://github.com/wrysdufe/TapMouse/releases/tag/v2.0)　|　[反馈问题](https://github.com/wrysdufe/TapMouse/issues)

## 安装

1. 下载上面的 ZIP，解压后将「轻点鼠标.app」拖入「应用程序」。预编译版要求 Apple Silicon 和 macOS 27.3 或更高版本。仅在 macOS 27.3 和一款 Magic Mouse 上实测。
2. 打开应用。原版使用本地临时签名，未经 Apple 公证，macOS 可能阻止运行。可先审阅源码并自行编译。
3. 点击「开启辅助功能权限」，按系统提示操作。跨应用模拟鼠标操作需要广泛的系统控制权限，请确认信任应用后再授权。若状态没有更新，从菜单栏退出并重新打开应用。
4. 将指针放在「在这里测试单击」上，轻点鼠标表面。关闭窗口后，菜单栏鼠标图标可用于调整设置、暂停或退出。

## 手势

| 操作 | 效果 |
| --- | --- |
| 轻点一下或快速轻点两下 | 单击或双击 |
| 仅一根手指接触并滑动 | 移动指针，抬起停止 |
| 按住 Option 再滑动 | 滚动页面 |
| 取消勾选「触摸板模式」 | 恢复单指滚动，保留轻点单击 |

**指针不动时**，先抬起其他手指。2.0 检测到第二个触点时会暂停指针移动，即使另一根手指只是搭在鼠标上。滑动时应用会短暂拦截连续滚动，可能影响同时使用的其他滚动设备。

## 从源码构建

需要 macOS 和 Xcode Command Line Tools。请在本地非云同步目录中解压源代码，在仓库根目录执行以下命令。

```sh
bash work/build.sh
open outputs/轻点鼠标.app
```

构建脚本包含 7 项轻点测试和 13 项指针测试。测试使用模拟输入，真机手感与设备兼容性需另行确认。应用依赖非公开的 MultitouchSupport 框架，仅识别设备族 0x70，系统更新可能影响兼容性。应用不包含联网或遥测代码。

## English

[Download v2.0](https://github.com/wrysdufe/TapMouse/releases/download/v2.0/TapMouse-2.0-arm64.zip) for Apple Silicon, macOS 27.3 or later. The interface is in Chinese. Extract the ZIP, move the app to Applications and launch it. The build is ad hoc signed and not notarized. Review the source before granting system-wide Accessibility control. Restart the app if the permission status does not refresh.

Tap to click, double tap to double-click, or slide **one finger only** to move the pointer. A second resting finger pauses movement. Hold Option to scroll, or uncheck **触摸板模式** to restore native scrolling while keeping tap-to-click. The private touch API may change across macOS versions.

[MIT License](LICENSE) · Independent project, unaffiliated with Apple.
