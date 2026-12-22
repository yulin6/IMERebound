# IMERebound · 回弹

**退出密码框，回到刚才的输入法。** 即使中途切换了应用。

A small macOS background helper that restores your previous input source after secure input ends, even across apps. [English guide](README.en.md)

例如，你正用中文写消息，切到浏览器登录。密码框让 macOS 换成了 ABC，你直接切回聊天窗口，输入法却仍然是 ABC。IMERebound 会等安全输入结束，再尝试切回原来的输入源。

| 场景 | 行为 |
| --- | --- |
| 安全输入仍开启 | 不切换输入法 |
| 退出密码框，或直接切到另一个 App | 如果仍是系统切入的 ASCII 输入源，尝试恢复原输入源 |
| macOS 已自行恢复，或你选了另一个输入源 | 不再切换 |
| 平时手动切到英文 | 保留手动选择，不强制使用中文 |

## 直接安装 · 无需 Xcode

**[下载 IMERebound 1.0.0 通用安装包 (.dmg)](https://github.com/yulin6/IMERebound/releases/download/v1.0.0/IMERebound-1.0.0-macOS-universal.dmg)** · [发布说明和校验文件](https://github.com/yulin6/IMERebound/releases/tag/v1.0.0)

支持 macOS 13 及以上，包含 Apple 芯片和 Intel 两种架构。打开磁盘映像，双击 **IMERebound Installer**，选择「安装或更新」。完成后推出映像即可。程序立即在后台运行，以后随当前用户登录自动启动。无需终端、管理员权限或开发工具。要卸载，再次打开安装器，选择「卸载」。

> 此版本仅有本地 ad-hoc 签名，未经 Apple Developer ID 签名和公证。macOS 可能阻止首次打开。请确认下载来源并参阅 [Apple 的安全说明](https://support.apple.com/zh-cn/102445)，不要关闭系统安全保护。

## 从源码安装与更新（可选）

需要 macOS 图形登录会话，以及 Xcode 或 Command Line Tools 提供的 Swift 编译器。运行 `xcrun swiftc --version` 可检查编译环境。若缺少工具，运行 `xcode-select --install` 并完成系统安装提示。

1. 在 GitHub 选择 **Code → Download ZIP** 并解压，或克隆仓库。
2. 在项目根目录打开终端，运行：

   ```sh
   zsh ./启用并登录自启.command
   ```

3. 看到 `state = running` 即可关闭终端。以后登录时自动运行，不需要管理员权限。更新时，用新版源码重新运行同一个脚本。

脚本在本机编译，不下载预编译程序。没有菜单栏图标或设置窗口。要确认服务状态：

```sh
launchctl print "gui/$(id -u)/io.github.imerebound.agent" | grep 'state = running'
```

## 验证效果

先选中常用输入法，在浏览器中点一个**空白密码框**，不用输入密码。看到系统切换到 ABC 后，直接切回原来的普通文本框。等安全输入结束，观察菜单栏是否恢复。也可在同一网页内从密码框切到普通框。

## 兼容性与限制

- 按 macOS 的输入源 ID 记录之前的输入法或输入模式，没有品牌白名单，也不要求英文布局一定是 ABC。目标必须仍处于启用状态，并允许 macOS 直接选中。
- 如果中英文只是同一个输入法内部的状态，系统未更换输入源 ID，工具无法控制该内部状态。
- 依据系统安全输入标志和输入源切换时间判断，并不读取密码框。两种通知可能先后到达，相隔很短的手动选择也可能被误判。若其他应用持续占用安全输入，恢复会推迟。启动时已在密码框里，则可能不知道之前使用的输入法。
- 只在需要确认切换时启动短时定时器，不持续强制切换。安全输入结束后最多尝试 4 次。如果没有恢复，检查输入源是否启用，尝试暂停其他输入法管理工具，并检查系统的“自动切换到文稿的输入法”设置。
- **验证范围**：在 Apple 芯片、macOS 26.3.2 上，用豆包拼音与 ABC 测试了跨应用恢复（本地测试窗口模拟安全输入，切到另一应用）。其他输入源组合通过模拟测试，并非逐款实机认证。

## 隐私与实现

不监听按键，不读取文字、剪贴板、网页或窗口标题，不联网，不写活动日志，也不请求辅助功能或输入监控权限。只在内存中保留判断恢复所需的状态。通过 macOS TIS 查询和选择输入源；应用切换仅触发重新检查，不会清空待恢复状态。

- [恢复规则](Sources/Recovery.swift) · [macOS 接口与事件](Sources/main.swift) · [测试用例](Tests/main.swift)
- `./test.sh` 运行状态机测试并编译程序；`./test.sh --live` 另检查当前输入源是否可选，不修改输入法。

## 卸载

在项目根目录执行以下命令，或双击同名脚本：

```sh
zsh ./停止并取消自启.command
```

脚本停止当前用户的服务，删除以下两项。无需重启，源码目录可另行删除。

- `~/Library/Application Support/IMERebound/IMERebound`
- `~/Library/LaunchAgents/io.github.imerebound.agent.plist`

## 反馈

请在 Issues 中说明 macOS 版本、输入法名称、切换前后的应用、是否跨应用，以及实际输入源变化顺序。**请不要附上密码、验证码、登录链接或带有个人信息的截图。**

## 许可证

[MIT](LICENSE)
