# IMERebound

[中文说明](README.md)

Restore the input source you used before a password field, even if you switch apps before leaving the field. IMERebound runs in your macOS login session without a Dock or menu bar icon.

## Install without Xcode

[Download the universal macOS installer (.dmg)](https://github.com/yulin6/IMERebound/releases/download/v1.0.0/IMERebound-1.0.0-macOS-universal.dmg) · [Release notes and checksum](https://github.com/yulin6/IMERebound/releases/tag/v1.0.0)

For macOS 13 or later on Apple silicon or Intel. Open the disk image, double-click **IMERebound Installer**, choose **Install or update**, then eject the image. The helper runs immediately and at login. No Terminal, administrator privileges or developer tools required. Reopen the installer and select **Uninstall** to remove it.

> Ad-hoc signed only, without Developer ID signing or Apple notarization. Gatekeeper may block first launch. Verify the download source and review [Apple’s security guidance](https://support.apple.com/en-us/102445). Do not disable system security protections.

## Build from source (optional)

Download and extract the repository ZIP or clone it. You need a graphical macOS session and a Swift compiler from Xcode or the Command Line Tools (`xcode-select --install`). Run from the repository root:

```sh
zsh ./启用并登录自启.command
```

The script builds locally and installs a per-user LaunchAgent. Once you see `state = running`, close Terminal. Run the same script with updated sources to upgrade.

## Try it

Select your usual IME, focus an empty password field that switches the Mac to ABC, then switch directly to another app with an ordinary text field. No password is needed. The helper waits until secure input ends before attempting to restore your previous source.

- Uses macOS input source IDs, not a list of vendors. The old source must still be enabled and selectable. Internal mode changes that share the same ID are invisible to the helper.
- Does not force a particular language. It leaves a different selection alone and retries at most four times. Timing is heuristic: a manual change very close to secure input can be misclassified. If secure input stays active, restoration waits. Starting inside a password field may leave no prior source to restore.
- Tested on Apple silicon with macOS 26.3.2, Doubao Pinyin and ABC, using a local secure-input simulation across apps. Other combinations are simulated, not vendor-certified.
- No keystroke monitoring, text capture, Accessibility or Input Monitoring permissions, network requests or activity logs. Source state stays in memory.

## Test and uninstall

```sh
./test.sh          # Test the state machine and compile the helper
./test.sh --live   # Also check that the current source is selectable
zsh ./停止并取消自启.command  # Stop and uninstall
```

The uninstall script removes the executable in `~/Library/Application Support/IMERebound/` and `~/Library/LaunchAgents/io.github.imerebound.agent.plist`. Delete the checkout separately if desired.

When reporting a problem, include macOS version, IME, apps and input-source sequence. Do not include passwords, login URLs or other personal data.

## License

[MIT](LICENSE)
