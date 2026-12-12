import AppKit
import LyricsCore
import os

/// Polls the Spotify desktop app via AppleScript and reports snapshots on the main actor.
///
/// All AppleScript work happens on one serial queue (`NSAppleScript` is not thread-safe).
final class SpotifyMonitor: @unchecked Sendable {
    static let bundleID = "com.spotify.client"
    static let activeInterval: TimeInterval = 0.5
    static let idleInterval: TimeInterval = 2.0

    private let log = Logger(subsystem: "io.github.daitam.lyrificator", category: "spotify")
    private let queue = DispatchQueue(label: "io.github.daitam.lyrificator.spotify")
    private let handler: @MainActor @Sendable (PlayerSnapshot) -> Void

    // Accessed only on `queue`.
    private var script: NSAppleScript?
    private var timer: DispatchSourceTimer?
    private var currentInterval: TimeInterval = 0
    private var lastSnapshot: PlayerSnapshot?
    private var observer: NSObjectProtocol?
    private var permissionGranted = false

    private static let source = """
    with timeout of 2 seconds
        tell application "Spotify"
            set s to (player state as string)
            if s is "stopped" then return {s}
            set t to current track
            return {s, (id of t), (name of t), (artist of t), (album of t), (duration of t), (player position)}
        end tell
    end timeout
    """

    init(handler: @escaping @MainActor @Sendable (PlayerSnapshot) -> Void) {
        self.handler = handler
    }

    func start() {
        observer = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("com.spotify.client.PlaybackStateChanged"), object: nil, queue: nil
        ) { [weak self] _ in
            guard let self else { return }
            self.queue.async { self.poll() }
        }
        queue.async { self.poll() }
    }

    // MARK: - Queue-confined

    private func poll() {
        let snapshot = readSnapshot()
        reschedule(interval: snapshot.state == .notRunning ? Self.idleInterval : Self.activeInterval)

        if snapshot != lastSnapshot {
            if snapshot.state != lastSnapshot?.state || snapshot.track != lastSnapshot?.track {
                log.notice("state=\(snapshot.state.rawValue, privacy: .public) track=\(snapshot.track?.title ?? "-", privacy: .public) pos=\(snapshot.position)")
            }
            lastSnapshot = snapshot
        }
        let handler = self.handler
        Task { @MainActor in handler(snapshot) }
    }

    private func reschedule(interval: TimeInterval) {
        guard interval != currentInterval || timer == nil else { return }
        currentInterval = interval
        timer?.cancel()
        let t = DispatchSource.makeTimerSource(queue: queue)
        t.schedule(deadline: .now() + interval, repeating: interval, leeway: .milliseconds(50))
        t.setEventHandler { [weak self] in self?.poll() }
        t.resume()
        timer = t
    }

    private func readSnapshot() -> PlayerSnapshot {
        // Check before scripting: `tell application "Spotify"` would launch it.
        let running = NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleID)
            .contains { !$0.isTerminated }
        guard running else { return .notRunning }

        if script == nil {
            let s = NSAppleScript(source: Self.source)
            var compileError: NSDictionary?
            if s?.compileAndReturnError(&compileError) != true {
                log.error("AppleScript compile failed: \(String(describing: compileError), privacy: .public)")
                return .notRunning
            }
            script = s
        }

        var error: NSDictionary?
        guard let result = script?.executeAndReturnError(&error), error == nil else {
            let code = (error?[NSAppleScript.errorNumber] as? Int) ?? 0
            switch code {
            case -1743:  // errAEEventNotPermitted (permission revoked while running)
                permissionGranted = false
                return .permissionDeniedSnapshot
            case -1712 where !permissionGranted:  // timed out while the consent prompt is up
                return .permissionDeniedSnapshot
            case -600, -609, -1712, -1728:  // not running / connection invalid / timeout / no current track
                return code == -1728 ? PlayerSnapshot(state: .stopped) : .notRunning
            default:
                log.error("AppleScript error \(code): \(String(describing: error), privacy: .public)")
                return .notRunning
            }
        }
        permissionGranted = true
        return PlayerSnapshot(raw: Self.rawFields(from: result))
    }

    static func rawFields(from list: NSAppleEventDescriptor) -> RawSpotifyFields {
        func string(_ i: Int) -> String? {
            i <= list.numberOfItems ? list.atIndex(i)?.stringValue : nil
        }
        func number(_ i: Int) -> Double? {
            guard i <= list.numberOfItems, let d = list.atIndex(i) else { return nil }
            let value = d.doubleValue
            return value.isFinite ? value : nil
        }
        return RawSpotifyFields(state: string(1), id: string(2), name: string(3), artist: string(4),
                                album: string(5), durationMs: number(6), position: number(7))
    }
}
