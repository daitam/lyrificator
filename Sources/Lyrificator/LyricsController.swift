import Combine
import Foundation
import LyricsCore
import os

/// Ties Spotify playback, lyrics lookup and the timeline together for the UI.
@MainActor
final class LyricsController: ObservableObject {
    @Published private(set) var track: Track?
    @Published private(set) var playerState: PlayerState = .notRunning
    @Published private(set) var status: LyricsStatus = .spotifyNotRunning
    @Published private(set) var window: LyricWindow = .empty
    @Published private(set) var shouldShowOverlay = false

    let settings: Settings

    private let log = Logger(subsystem: "io.github.daitam.lyrificator", category: "lyrics")
    private let provider: LyricsProvider
    private var monitor: SpotifyMonitor?
    private var clock = PlaybackClock()
    private var timeline: LyricsTimeline?
    private var fetchTask: Task<Void, Never>?
    private var ticker: Timer?
    private var cancellables: Set<AnyCancellable> = []

    init(settings: Settings, provider: LyricsProvider = LyricsProvider()) {
        self.settings = settings
        self.provider = provider
    }

    func start() {
        monitor = SpotifyMonitor { [weak self] snapshot in self?.apply(snapshot) }
        monitor?.start()

        let ticker = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(ticker, forMode: .common)
        self.ticker = ticker

        settings.$overlayEnabled.dropFirst().sink { [weak self] _ in
            DispatchQueue.main.async { self?.updateVisibility() }
        }.store(in: &cancellables)
        settings.$timingOffset.dropFirst().sink { [weak self] _ in
            DispatchQueue.main.async { self?.tick() }
        }.store(in: &cancellables)
    }

    // MARK: - Snapshots

    private func apply(_ snapshot: PlayerSnapshot) {
        playerState = snapshot.state
        clock.update(position: snapshot.position, isPlaying: snapshot.state == .playing,
                     at: ProcessInfo.processInfo.systemUptime)

        if snapshot.track?.id != track?.id {
            trackChanged(to: snapshot.track)
        }

        if snapshot.permissionDenied {
            status = .permissionNeeded
        } else if snapshot.state == .notRunning {
            status = .spotifyNotRunning
        } else if track == nil {
            status = .nothingPlaying
        } else if status == .spotifyNotRunning || status == .permissionNeeded || status == .nothingPlaying {
            // Spotify came back with the same track: restore the status from the timeline.
            status = timeline != nil ? .synced : (fetchTask != nil ? .loading : .notFound)
        }

        tick()
    }

    private func trackChanged(to newTrack: Track?) {
        fetchTask?.cancel()
        fetchTask = nil
        track = newTrack
        timeline = nil
        window = .empty

        guard let newTrack else { return }
        status = .loading
        fetchTask = Task { [weak self, provider] in
            let result: LyricsResult
            do {
                result = try await provider.lyrics(for: newTrack)
            } catch {
                // Not cached by the provider; retried the next time this track starts.
                result = .notFound
            }
            guard let self, !Task.isCancelled, self.track?.id == newTrack.id else { return }  // stale
            self.fetchTask = nil
            self.log.notice("lyrics for \(newTrack.title, privacy: .public): \(String(describing: LyricsStatus(result: result)), privacy: .public)")
            if case .synced(let lines) = result { self.timeline = LyricsTimeline(lines: lines) }
            self.status = LyricsStatus(result: result)
            self.tick()
        }
    }

    // MARK: - Ticking

    private func tick() {
        if let timeline {
            let position = clock.position(at: ProcessInfo.processInfo.systemUptime)
            let newWindow = timeline.window(at: position, offset: settings.timingOffset)
            if newWindow != window { window = newWindow }
        }
        updateVisibility()
    }

    private func updateVisibility() {
        let show = OverlayRules.shouldShow(enabled: settings.overlayEnabled, state: playerState, status: status)
        if show != shouldShowOverlay { shouldShowOverlay = show }
    }
}
