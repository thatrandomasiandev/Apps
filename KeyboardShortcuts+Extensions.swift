import Foundation
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let toggleEpoxyPaste = Self("toggleEpoxyPaste", default: .init(.v, modifiers: [.command, .shift]))
    static let activatePaste = Self("activatePaste", default: .init(.v, modifiers: [.command, .option]))
    static let activatePasteStack = Self("activatePasteStack", default: .init(.c, modifiers: [.control, .command]))
    static let nextClip = Self("nextClip", default: .init(.rightArrow, modifiers: [.command]))
    static let previousClip = Self("previousClip", default: .init(.leftArrow, modifiers: [.command]))
} 
