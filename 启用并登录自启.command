#!/bin/zsh -f
set -eu
umask 077
cd "${0:A:h}"
L=io.github.imerebound.agent
d=gui/$(id -u)
dir="$HOME/Library/Application Support/IMERebound"
p="$HOME/Library/LaunchAgents/$L.plist"
swiftc -O Sources/*.swift -o IMERebound
./IMERebound --check
mkdir -p "$dir" "$HOME/Library/LaunchAgents"
if launchctl print "$d/$L" >/dev/null 2>&1; then launchctl bootout "$d/$L"; fi
install -m 700 IMERebound "$dir/IMERebound"
plutil -create xml1 "$p"
plutil -insert Label -string "$L" "$p"
plutil -insert ProgramArguments -json '[]' "$p"
plutil -insert ProgramArguments.0 -string "$dir/IMERebound" "$p"
plutil -insert LimitLoadToSessionType -string Aqua "$p"
plutil -insert RunAtLoad -bool true "$p"
plutil -insert KeepAlive -json '{"SuccessfulExit":false}' "$p"
plutil -lint "$p"
launchctl enable "$d/$L"
launchctl bootstrap "$d" "$p"
sleep 1
launchctl print "$d/$L" | grep 'state = running'
