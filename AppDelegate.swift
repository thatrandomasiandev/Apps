//App-Delegate/EpoxyPaste
//Created by Joshua Terranova


import Cocoa
import SwiftUI
import SwiftData
import KeyboardShortcuts
import AVFoundation

final class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var popover: NSPopover!
    var monitor: PasteboardMonitor!
    var modelContainer: ModelContainer!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateMenuBarIcon),
            name: .showInMenuBarChanged,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(animateMenuBarIcon),
            name: .newClipAdded,
            object: nil
        )
        updateMenuBarIcon()

        let contentView = ContentView().environmentObject(monitor)
        let hosting    = NSHostingController(rootView: contentView)
        popover        = NSPopover()
        popover.behavior            = .transient
        popover.contentSize         = NSSize(width: 360, height: 500)
        popover.contentViewController = hosting

        // Set up keyboard shortcut
        KeyboardShortcuts.onKeyDown(for: .toggleEpoxyPaste) { [weak self] in
            self?.togglePopover(nil)
        }
        KeyboardShortcuts.onKeyDown(for: .activatePaste) { [weak self] in
            // TODO: Implement activate paste action
        }
        KeyboardShortcuts.onKeyDown(for: .activatePasteStack) { [weak self] in
            // TODO: Implement activate paste stack action
        }
        KeyboardShortcuts.onKeyDown(for: .nextClip) { [weak self] in
            // TODO: Implement next clip navigation
        }
        KeyboardShortcuts.onKeyDown(for: .previousClip) { [weak self] in
            // TODO: Implement previous clip navigation
        }
    }

    @objc private func updateMenuBarIcon() {
        let show = UserDefaults.standard.bool(forKey: "showInMenuBar")
        if show {
            if statusItem == nil {
                statusItem = NSStatusBar.system.statusItem(
                    withLength: NSStatusItem.variableLength
                )
                if let btn = statusItem?.button {
                    btn.image   = NSImage(
                        systemSymbolName: "clipboard",
                        accessibilityDescription: "EpoxyPaste"
                    )
                    btn.action  = #selector(togglePopover(_:))
                    btn.target  = self
                    btn.wantsLayer = true // Enable layer-backing for animation
                }
            }
        } else if let item = statusItem {
            NSStatusBar.system.removeStatusItem(item)
            statusItem = nil
        }
    }

    @objc private func animateMenuBarIcon() {
        guard let btn = statusItem?.button else { return }
        btn.wantsLayer = true // Ensure layer-backing

        // 1. Spin (multiple flips)
        let spin = CABasicAnimation(keyPath: "transform.rotation.y")
        spin.fromValue = 0
        spin.toValue = Double.pi * 6 // 3 full spins
        spin.duration = 0.6
        spin.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        // 2. Scale (pop)
        let scale = CABasicAnimation(keyPath: "transform.scale")
        scale.fromValue = 1.0
        scale.toValue = 1.4
        scale.autoreverses = true
        scale.duration = 0.3
        scale.beginTime = 0.0

        // 3. Shake (X translation)
        let shake = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shake.values = [0, -8, 8, -8, 8, 0]
        shake.keyTimes = [0, 0.2, 0.4, 0.6, 0.8, 1]
        shake.duration = 0.6

        // 4. Group them
        let group = CAAnimationGroup()
        group.animations = [spin, scale, shake]
        group.duration = 0.6
        group.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        btn.layer?.add(group, forKey: "chaoticFlip")

        // Play the 'Funk' sound if enabled
        if UserDefaults.standard.bool(forKey: "soundEffects") {
            NSSound(named: "Funk")?.play()
        }
    }

    @objc private func togglePopover(_ sender: Any?) {
        guard let btn = statusItem?.button else { return }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(
                relativeTo: btn.bounds,
                of: btn,
                preferredEdge: .minY
            )
            popover.contentViewController?.view.window?.becomeKey()
        }
    }
    
    func closePopover() {
        if popover.isShown {
            popover.performClose(nil)
        }
    }
}


