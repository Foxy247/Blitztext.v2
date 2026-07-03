import Cocoa
import Observation

enum ShortcutModifier: String, Codable, CaseIterable, Hashable {
    case function
    case shift
    case control
    case option
    case command

    var displayName: String {
        switch self {
        case .function: return "fn"
        case .shift: return "Shift"
        case .control: return "Ctrl"
        case .option: return "Option"
        case .command: return "Cmd"
        }
    }

    var sortOrder: Int {
        switch self {
        case .function: return 0
        case .control: return 1
        case .option: return 2
        case .shift: return 3
        case .command: return 4
        }
    }
}

struct ShortcutDefinition: Codable, Equatable, Hashable {
    static let escapeKeyCode: UInt16 = 53

    var keyCode: UInt16?
    var keyLabel: String?
    var modifiers: Set<ShortcutModifier>

    init(
        keyCode: UInt16? = nil,
        keyLabel: String? = nil,
        modifiers: Set<ShortcutModifier> = []
    ) {
        self.keyCode = keyCode
        self.keyLabel = keyLabel
        self.modifiers = modifiers
    }

    var isEmpty: Bool {
        keyCode == nil && modifiers.isEmpty
    }

    var isReserved: Bool {
        keyCode == Self.escapeKeyCode
    }

    var normalizedIdentifier: String {
        let modifierPart = modifiers
            .sorted { $0.sortOrder < $1.sortOrder }
            .map(\.rawValue)
            .joined(separator: "+")
        let keyPart = keyCode.map(String.init) ?? "modifier-only"
        return "\(modifierPart)|\(keyPart)"
    }

    var displayLabel: String {
        let parts = modifiers
            .sorted { $0.sortOrder < $1.sortOrder }
            .map(\.displayName) + keyDisplayParts

        return parts.isEmpty ? "Unbelegt" : parts.joined(separator: " + ")
    }

    private var keyDisplayParts: [String] {
        guard let keyCode else { return [] }
        return [keyLabel?.trimmingCharacters(in: .whitespacesAndNewlines).nonEmpty ?? Self.fallbackLabel(for: keyCode)]
    }

    static func fromKeyEvent(_ event: NSEvent) -> ShortcutDefinition {
        ShortcutDefinition(
            keyCode: UInt16(event.keyCode),
            keyLabel: keyLabel(from: event),
            modifiers: modifiers(from: event.modifierFlags)
        )
    }

    static func modifierOnly(from event: NSEvent) -> ShortcutDefinition {
        ShortcutDefinition(modifiers: modifiers(from: event.modifierFlags))
    }

    static func modifiers(from flags: NSEvent.ModifierFlags) -> Set<ShortcutModifier> {
        let normalized = flags.intersection(.deviceIndependentFlagsMask)
        var result = Set<ShortcutModifier>()

        if normalized.contains(.function) { result.insert(.function) }
        if normalized.contains(.shift) { result.insert(.shift) }
        if normalized.contains(.control) { result.insert(.control) }
        if normalized.contains(.option) { result.insert(.option) }
        if normalized.contains(.command) { result.insert(.command) }

        return result
    }

    static func defaultsByWorkflow() -> [WorkflowType: ShortcutDefinition] {
        [
            .transcription: ShortcutDefinition(modifiers: [.function, .shift]),
            .localTranscription: ShortcutDefinition(modifiers: [.function, .shift, .control]),
            .textImprover: ShortcutDefinition(modifiers: [.function, .control]),
            .dampfAblassen: ShortcutDefinition(modifiers: [.function, .option]),
            .emojiText: ShortcutDefinition(modifiers: [.function, .command])
        ]
    }

    static func normalizedShortcuts(_ shortcuts: [WorkflowType: ShortcutDefinition]) -> [WorkflowType: ShortcutDefinition] {
        var result = defaultsByWorkflow()
        for (type, shortcut) in shortcuts {
            result[type] = shortcut
        }
        return result
    }

    static func fallbackLabel(for keyCode: UInt16) -> String {
        switch keyCode {
        case 0: return "A"
        case 1: return "S"
        case 2: return "D"
        case 3: return "F"
        case 4: return "H"
        case 5: return "G"
        case 6: return "Z"
        case 7: return "X"
        case 8: return "C"
        case 9: return "V"
        case 11: return "B"
        case 12: return "Q"
        case 13: return "W"
        case 14: return "E"
        case 15: return "R"
        case 16: return "Y"
        case 17: return "T"
        case 18: return "1"
        case 19: return "2"
        case 20: return "3"
        case 21: return "4"
        case 22: return "6"
        case 23: return "5"
        case 24: return "="
        case 25: return "9"
        case 26: return "7"
        case 27: return "-"
        case 28: return "8"
        case 29: return "0"
        case 30: return "]"
        case 31: return "O"
        case 32: return "U"
        case 33: return "["
        case 34: return "I"
        case 35: return "P"
        case 36: return "Return"
        case 37: return "L"
        case 38: return "J"
        case 39: return "'"
        case 40: return "K"
        case 41: return ";"
        case 42: return "\\"
        case 43: return ","
        case 44: return "/"
        case 45: return "N"
        case 46: return "M"
        case 47: return "."
        case 48: return "Tab"
        case 49: return "Space"
        case 50: return "`"
        case 51: return "Delete"
        case 53: return "Esc"
        case 65: return "."
        case 67: return "*"
        case 69: return "+"
        case 71: return "Clear"
        case 75: return "/"
        case 76: return "Enter"
        case 78: return "-"
        case 81: return "="
        case 82: return "0"
        case 83: return "1"
        case 84: return "2"
        case 85: return "3"
        case 86: return "4"
        case 87: return "5"
        case 88: return "6"
        case 89: return "7"
        case 91: return "8"
        case 92: return "9"
        case 96: return "F5"
        case 97: return "F6"
        case 98: return "F7"
        case 99: return "F3"
        case 100: return "F8"
        case 101: return "F9"
        case 103: return "F11"
        case 105: return "F13"
        case 106: return "F16"
        case 107: return "F14"
        case 109: return "F10"
        case 111: return "F12"
        case 113: return "F15"
        case 114: return "Help"
        case 115: return "Home"
        case 116: return "Page Up"
        case 117: return "Forward Delete"
        case 118: return "F4"
        case 119: return "End"
        case 120: return "F2"
        case 121: return "Page Down"
        case 122: return "F1"
        case 123: return "Left"
        case 124: return "Right"
        case 125: return "Down"
        case 126: return "Up"
        default: return "Key \(keyCode)"
        }
    }

    private static func keyLabel(from event: NSEvent) -> String {
        let raw = event.charactersIgnoringModifiers?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !raw.isEmpty else {
            return fallbackLabel(for: UInt16(event.keyCode))
        }

        if raw == " " { return "Space" }
        if raw.count == 1 { return raw.uppercased() }
        return raw
    }
}

private extension String {
    var nonEmpty: String? {
        isEmpty ? nil : self
    }
}

enum HotkeyMode: String, Codable, CaseIterable, Identifiable {
    case hold    // Tasten halten = aufnehmen, loslassen = stoppen
    case toggle  // Einmal drücken = starten, nochmal/Escape = stoppen

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .hold: return "Halten"
        case .toggle: return "Drücken"
        }
    }

    var description: String {
        switch self {
        case .hold: return "Tasten halten zum Aufnehmen, loslassen zum Stoppen"
        case .toggle: return "Einmal drücken zum Starten, nochmal oder Escape zum Stoppen"
        }
    }
}

enum HotkeyEvent {
    case down(WorkflowType)  // Keys pressed
    case up(WorkflowType)    // Keys released (for hold mode)
    case cancel              // Escape pressed
}

@Observable
@MainActor
final class HotkeyService {
    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var globalKeyUpMonitor: Any?
    private var localKeyUpMonitor: Any?
    private var keyMonitor: Any?
    private var localKeyMonitor: Any?
    private var shortcuts = ShortcutDefinition.defaultsByWorkflow()
    private var activeCombo: WorkflowType?
    private var pendingModifierHotkey: DispatchWorkItem?
    private var isCapturingShortcut = false
    private var suppressHotkeysUntil = Date.distantPast

    var onHotkeyEvent: ((HotkeyEvent) -> Void)?

    func start() {
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            Task { @MainActor in
                self?.handleFlags(event)
            }
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            Task { @MainActor in
                self?.handleFlags(event)
            }
            return event
        }
        keyMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            Task { @MainActor in
                self?.handleKeyDown(event)
            }
        }
        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            Task { @MainActor in
                self?.handleKeyDown(event)
            }
            return event
        }
        globalKeyUpMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyUp) { [weak self] event in
            Task { @MainActor in
                self?.handleKeyUp(event)
            }
        }
        localKeyUpMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyUp) { [weak self] event in
            Task { @MainActor in
                self?.handleKeyUp(event)
            }
            return event
        }
    }

    func stop() {
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        if let globalKeyUpMonitor { NSEvent.removeMonitor(globalKeyUpMonitor) }
        if let localKeyUpMonitor { NSEvent.removeMonitor(localKeyUpMonitor) }
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        if let localKeyMonitor { NSEvent.removeMonitor(localKeyMonitor) }
        globalMonitor = nil
        localMonitor = nil
        globalKeyUpMonitor = nil
        localKeyUpMonitor = nil
        keyMonitor = nil
        localKeyMonitor = nil
        pendingModifierHotkey?.cancel()
        pendingModifierHotkey = nil
    }

    func updateShortcuts(_ shortcuts: [WorkflowType: ShortcutDefinition]) {
        self.shortcuts = ShortcutDefinition.normalizedShortcuts(shortcuts)
    }

    func beginShortcutCapture() {
        pendingModifierHotkey?.cancel()
        pendingModifierHotkey = nil
        activeCombo = nil
        suppressHotkeysUntil = .distantFuture
        isCapturingShortcut = true
    }

    func endShortcutCapture() {
        pendingModifierHotkey?.cancel()
        pendingModifierHotkey = nil
        activeCombo = nil
        isCapturingShortcut = false
        suppressHotkeysUntil = Date().addingTimeInterval(0.25)
    }

    private func handleFlags(_ event: NSEvent) {
        guard shouldHandleHotkeyEvent else { return }

        let modifiers = ShortcutDefinition.modifiers(from: event.modifierFlags)
        pendingModifierHotkey?.cancel()
        pendingModifierHotkey = nil

        if let activeCombo,
           let activeShortcut = shortcuts[activeCombo],
           activeShortcut.keyCode == nil,
           activeShortcut.modifiers != modifiers {
            self.activeCombo = nil
            onHotkeyEvent?(.up(activeCombo))
            return
        }

        if let activeCombo,
           let activeShortcut = shortcuts[activeCombo],
           activeShortcut.keyCode != nil,
           !modifiersMatch(activeShortcut, currentModifiers: modifiers) {
            self.activeCombo = nil
            onHotkeyEvent?(.up(activeCombo))
            return
        }

        guard activeCombo == nil,
              let combo = workflowMatchingModifierOnlyShortcut(modifiers: modifiers) else {
            return
        }

        let workItem = DispatchWorkItem { [weak self] in
            guard let self, self.activeCombo == nil else { return }
            self.activeCombo = combo
            self.onHotkeyEvent?(.down(combo))
        }
        pendingModifierHotkey = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: workItem)
    }

    private func handleKeyDown(_ event: NSEvent) {
        guard shouldHandleHotkeyEvent else { return }
        guard !event.isARepeat else { return }
        pendingModifierHotkey?.cancel()
        pendingModifierHotkey = nil

        if UInt16(event.keyCode) == ShortcutDefinition.escapeKeyCode {
            handleEscape()
            return
        }

        guard activeCombo == nil,
              let combo = workflowMatchingKeyShortcut(event) else {
            return
        }

        activeCombo = combo
        onHotkeyEvent?(.down(combo))
    }

    private func handleKeyUp(_ event: NSEvent) {
        guard shouldHandleHotkeyEvent else { return }
        guard let combo = activeCombo,
              let shortcut = shortcuts[combo],
              shortcut.keyCode == UInt16(event.keyCode) else {
            return
        }

        activeCombo = nil
        onHotkeyEvent?(.up(combo))
    }

    private func handleEscape() {
        activeCombo = nil
        onHotkeyEvent?(.cancel)
    }

    private func workflowMatchingModifierOnlyShortcut(modifiers: Set<ShortcutModifier>) -> WorkflowType? {
        guard !modifiers.isEmpty else { return nil }

        return shortcuts.first { _, shortcut in
            shortcut.keyCode == nil && shortcut.modifiers == modifiers
        }?.key
    }

    private func workflowMatchingKeyShortcut(_ event: NSEvent) -> WorkflowType? {
        let keyCode = UInt16(event.keyCode)
        let modifiers = ShortcutDefinition.modifiers(from: event.modifierFlags)

        return shortcuts.first { _, shortcut in
            shortcut.keyCode == keyCode && shortcut.modifiers == modifiers
        }?.key
    }

    private func modifiersMatch(_ shortcut: ShortcutDefinition, currentModifiers: Set<ShortcutModifier>) -> Bool {
        shortcut.modifiers == currentModifiers
    }

    private var shouldHandleHotkeyEvent: Bool {
        !isCapturingShortcut && Date() >= suppressHotkeysUntil
    }
}
