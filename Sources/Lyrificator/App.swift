import AppKit
import Combine
import SwiftUI

@main
struct LyrificatorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("Lyrificator", systemImage: "music.note") {
            MenuContent(controller: delegate.controller, settings: delegate.settings)
        }
        .menuBarExtraStyle(.menu)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings: Settings
    let controller: LyricsController
    private var panel: OverlayPanel?
    private var cancellables: Set<AnyCancellable> = []

    override init() {
        settings = Settings()
        controller = LyricsController(settings: settings)
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // No Dock icon even when run as a bare executable (the bundle sets LSUIElement).
        NSApp.setActivationPolicy(.accessory)

        let panel = OverlayPanel(rootView: LyricsOverlayView(controller: controller, settings: settings))
        self.panel = panel
        reposition()

        NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)
            .sink { [weak self] _ in self?.reposition() }
            .store(in: &cancellables)

        settings.$fontSize
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.reposition() }
            .store(in: &cancellables)

        controller.$shouldShowOverlay
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] show in
                guard let panel = self?.panel else { return }
                if show {
                    self?.reposition()
                    panel.orderFrontRegardless()
                } else {
                    panel.orderOut(nil)
                }
            }
            .store(in: &cancellables)

        controller.start()
    }

    private func reposition() {
        panel?.positionBottomRight(height: OverlayPanel.height(forFontSize: settings.fontSize))
    }
}
