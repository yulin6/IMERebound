// An opaque TIS identifier is more precise than a language or app bundle ID:
// one input method can expose multiple selectable modes.
struct Source: Equatable {
    let id: String
    let ascii: Bool
    let layout: Bool

    func canReplace(_ original: Source) -> Bool {
        id != original.id && ascii && (layout || !original.ascii)
    }
}

struct Recovery {
    private var last: Source?
    private var candidate: Source?
    private var candidateUntil = 0.0
    private var original: Source?
    private var forcedID: String?
    private var inSecureInput = false
    private var readyAt = 0.0
    private var expiresAt = 0.0
    private var attempts = 0
    private(set) var nextDelay: Double?

    private mutating func clear() {
        original = nil
        forcedID = nil
        candidate = nil
        attempts = 0
    }

    // Called serially on the main run loop. A nil return never changes the IME.
    mutating func observe(_ current: Source?, secure: Bool, at now: Double) -> String? {
        nextDelay = nil
        defer { if let current { last = current } }

        // A TIS notification can arrive just before the secure-input flag.
        if !inSecureInput && original == nil {
            if let last, let current, current.id != last.id {
                candidate = current.canReplace(last) ? last : nil
                candidateUntil = now + 0.30
            }
            if now >= candidateUntil { candidate = nil }
        }

        if secure {
            if !inSecureInput {
                if original == nil { original = candidate ?? last ?? current }
                candidate = nil
                attempts = 0
            }
            inSecureInput = true
            if let original, let current, current.canReplace(original) {
                forcedID = current.id
            }
            // Secure input ending does not necessarily cause a TIS notification.
            nextDelay = forcedID == nil ? 0.25 : 0.10
            return nil
        }

        if inSecureInput {
            inSecureInput = false
            readyAt = now + 0.06
            expiresAt = now + 1.2
            if forcedID == nil, let original, let current, current.canReplace(original) {
                forcedID = current.id
            }
        }
        guard let original else {
            if candidate != nil { nextDelay = 0.06 }
            return nil
        }
        guard now < expiresAt, attempts < 4 else { clear(); return nil }
        guard let current else { nextDelay = 0.08; return nil }
        // Do not overwrite a user selection or macOS's own restoration.
        guard current.id == forcedID, current.canReplace(original) else {
            clear()
            return nil
        }
        nextDelay = 0.07
        guard now >= readyAt else { return nil }
        attempts += 1
        readyAt = now + 0.22
        return original.id
    }
}
