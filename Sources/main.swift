import AppKit
import Carbon

func property(_ source: TISInputSource, _ key: CFString) -> AnyObject? {
    guard let value = TISGetInputSourceProperty(source, key) else { return nil }
    return Unmanaged<AnyObject>.fromOpaque(value).takeUnretainedValue()
}

func currentSource() -> Source? {
    guard let ref = TISCopyCurrentKeyboardInputSource() else { return nil }
    let source = ref.takeRetainedValue()
    guard let id = property(source, kTISPropertyInputSourceID) as? String,
          let ascii = property(source, kTISPropertyInputSourceIsASCIICapable) as? Bool,
          let type = property(source, kTISPropertyInputSourceType) as? String else { return nil }
    return Source(id: id, ascii: ascii, layout: type == kTISTypeKeyboardLayout as String)
}

func selectable(_ id: String) -> TISInputSource? {
    let query = [kTISPropertyInputSourceID: id,
                 kTISPropertyInputSourceCategory: kTISCategoryKeyboardInputSource as String] as CFDictionary
    guard let ref = TISCreateInputSourceList(query, false),
          let sources = ref.takeRetainedValue() as? [TISInputSource] else { return nil }
    return sources.first { property($0, kTISPropertyInputSourceIsSelectCapable) as? Bool == true }
}

if CommandLine.arguments.contains("--check") {
    guard let source = currentSource(), selectable(source.id) != nil else {
        print("No selectable input source in this session.")
        exit(1)
    }
    print("OK: current input source is selectable. Secure input: \(IsSecureEventInputEnabled())")
    exit(0)
}

var recovery = Recovery()
var busy = false
var wake: Timer?
func sample() {
    guard !busy else { return }
    busy = true
    defer { busy = false }
    wake?.invalidate()
    wake = nil
    let source = currentSource()
    let result = recovery.observe(source, secure: IsSecureEventInputEnabled(),
                                  at: ProcessInfo.processInfo.systemUptime)
    if let id = result, let choice = selectable(id),
       currentSource() == source, !IsSecureEventInputEnabled() {
        _ = TISSelectInputSource(choice)
    }
    if let delay = recovery.nextDelay {
        let timer = Timer(timeInterval: delay, repeats: false) { _ in sample() }
        timer.tolerance = delay * 0.1
        wake = timer
        RunLoop.main.add(timer, forMode: .common)
    }
}

// App changes are observations, not a reason to discard a pending restoration.
let workspace = NSWorkspace.shared.notificationCenter
let events = [NSWorkspace.didActivateApplicationNotification, NSWorkspace.didWakeNotification,
              NSWorkspace.sessionDidBecomeActiveNotification].map { name in
    workspace.addObserver(forName: name, object: nil, queue: .main) { _ in sample() }
}
let token = DistributedNotificationCenter.default().addObserver(
    forName: Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
    object: nil, queue: .main) { _ in sample() }
sample()
RunLoop.main.run()
