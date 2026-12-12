import AppKit
import SwiftUI

/// Borderless, transparent, click-through panel floating above all windows on every Space.
final class OverlayPanel: NSPanel {
    static let width: CGFloat = 640
    static let margin: CGFloat = 24

    init<Content: View>(rootView: Content) {
        super.init(contentRect: NSRect(x: 0, y: 0, width: Self.width, height: 120),
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        level = .statusBar
        ignoresMouseEvents = true
        isMovable = false
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]

        let hosting = NSHostingView(rootView: rootView)
        hosting.sizingOptions = []
        contentView = hosting
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    /// Places the panel in the bottom-right corner of the main screen's visible frame.
    func positionBottomRight(height: CGFloat) {
        guard let visible = (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame else { return }
        let frame = NSRect(x: visible.maxX - Self.width - Self.margin,
                           y: visible.minY + Self.margin,
                           width: Self.width, height: height)
        setFrame(frame, display: true)
    }

    /// Height that fits three fixed-height rows at a given base font size.
    static func height(forFontSize size: CGFloat) -> CGFloat {
        OverlayMetrics.panelHeight(fontSize: size)
    }
}
