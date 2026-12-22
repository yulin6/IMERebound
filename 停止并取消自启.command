#!/bin/zsh -f
set -eu
L=io.github.imerebound.agent
s=gui/$(id -u)/$L
if launchctl print "$s" >/dev/null 2>&1; then launchctl bootout "$s"; fi
rm -f "$HOME/Library/LaunchAgents/$L.plist" "$HOME/Library/Application Support/IMERebound/IMERebound"
rmdir "$HOME/Library/Application Support/IMERebound" 2>/dev/null || true
echo "已停止并移除登录启动项。"
