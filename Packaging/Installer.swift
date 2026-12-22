import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let chinese = Locale.preferredLanguages.first?.hasPrefix("zh") == true
func tr(_ zh: String, _ en: String) -> String { chinese ? zh : en }

func run(_ action: String) throws -> String {
    let script = Bundle.main.url(forResource: action, withExtension: "command")!
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/bin/zsh")
    task.arguments = ["-f", script.path]
    let output = Pipe()
    task.standardOutput = output
    task.standardError = output
    try task.run()
    let data = output.fileHandleForReading.readDataToEndOfFile()
    task.waitUntilExit()
    let text = String(decoding: data, as: UTF8.self)
    if task.terminationStatus != 0 {
        throw NSError(domain: "IMERebound", code: Int(task.terminationStatus),
                      userInfo: [NSLocalizedDescriptionKey: text])
    }
    return text
}

app.activate(ignoringOtherApps: true)
let dialog = NSAlert()
dialog.messageText = "IMERebound 1.0.0"
dialog.informativeText = tr(
    "退出密码框后恢复之前的输入法。安装后立即启动，当前用户登录时自动运行。无菜单栏图标，不读取按键或输入内容。",
    "Restore the previous input source after secure input ends. Runs now and at login for this user, without a menu bar icon. No keystroke or text capture.")
dialog.addButton(withTitle: tr("安装或更新", "Install or update"))
dialog.addButton(withTitle: tr("取消", "Cancel")).keyEquivalent = "\u{1b}"
dialog.addButton(withTitle: tr("卸载", "Uninstall"))
let response = dialog.runModal()
let install = response == .alertFirstButtonReturn
guard install || response == .alertThirdButtonReturn else { exit(0) }
if !install {
    let confirm = NSAlert()
    confirm.messageText = tr("停止并卸载 IMERebound？", "Stop and uninstall IMERebound?")
    confirm.addButton(withTitle: tr("取消", "Cancel"))
    confirm.addButton(withTitle: tr("卸载", "Uninstall"))
    guard confirm.runModal() == .alertSecondButtonReturn else { exit(0) }
}
let result = NSAlert()
do {
    _ = try run(install ? "Install" : "Uninstall")
    result.messageText = install ? tr("已安装并启动", "Installed and running") : tr("已卸载", "Uninstalled")
    result.informativeText = install
        ? tr("现在可以推出磁盘映像。再次打开安装器即可卸载。", "You can eject the disk image. Reopen the installer to uninstall.")
        : tr("已移除后台程序和登录启动项。", "The agent and login item were removed.")
} catch {
    result.alertStyle = .warning
    result.messageText = tr("操作未完成", "Operation failed")
    result.informativeText = error.localizedDescription
}
result.runModal()
