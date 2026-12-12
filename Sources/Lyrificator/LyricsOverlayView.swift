import LyricsCore
import SwiftUI

/// Layout constants shared by the view and the panel.
enum OverlayMetrics {
    static let emphasisScale: CGFloat = 1.2
    static let dimmedOpacity: Double = 0.45
    static let outlineWidth: CGFloat = 1
    static let verticalPadding: CGFloat = 6
    static let scrollAnimation = Animation.easeInOut(duration: 0.35)
    static let crossfadeAnimation = Animation.easeInOut(duration: 0.25)

    /// Fixed row height that fits an emphasized (scaled) line.
    static func rowHeight(fontSize: CGFloat) -> CGFloat {
        (fontSize * emphasisScale * 1.3).rounded(.up)
    }

    static func panelHeight(fontSize: CGFloat) -> CGFloat {
        3 * rowHeight(fontSize: fontSize) + 2 * verticalPadding
    }
}

struct LyricsOverlayView: View {
    @ObservedObject var controller: LyricsController
    @ObservedObject var settings: Settings

    /// The window currently on screen; changes are applied with the right animation.
    @State private var shown: LyricWindow = .empty
    @State private var shownTrackID: String?
    /// Bumped for crossfades: a new id swaps the whole row stack with an opacity transition.
    @State private var generation = 0

    var body: some View {
        let rowHeight = OverlayMetrics.rowHeight(fontSize: settings.fontSize)
        GeometryReader { geo in
            ZStack(alignment: .topTrailing) {
                ForEach(shown.rows) { row in
                    rowView(row, width: geo.size.width, rowHeight: rowHeight)
                        .offset(y: CGFloat(row.role.rawValue) * rowHeight)
                        .transition(.asymmetric(
                            insertion: .offset(y: rowHeight).combined(with: .opacity),
                            removal: .offset(y: -rowHeight).combined(with: .opacity)
                        ))
                }
            }
            .frame(width: geo.size.width, height: 3 * rowHeight, alignment: .topTrailing)
            .id(generation)
            .transition(.opacity)
            .frame(maxHeight: .infinity, alignment: .center)
        }
        .padding(.vertical, OverlayMetrics.verticalPadding)
        .padding(.horizontal, 4)
        .clipped()
        .onAppear {
            shown = controller.window
            shownTrackID = controller.track?.id
        }
        .onChange(of: controller.window) { _, new in present(new) }
    }

    private func rowView(_ row: LyricRow, width: CGFloat, rowHeight: CGFloat) -> some View {
        let isCurrent = row.role == .current
        let scale = isCurrent ? OverlayMetrics.emphasisScale : 1
        return OutlinedText(text: row.text, size: settings.fontSize,
                            outlineWidth: OverlayMetrics.outlineWidth / scale,
                            outlineOpacity: isCurrent ? 1 : 0)  // only the current line is outlined
            // Leave room for the emphasis scale so scaled lines aren't cut off on the left.
            .frame(maxWidth: width / OverlayMetrics.emphasisScale, alignment: .trailing)
            .compositingGroup()
            .shadow(color: .black.opacity(0.6), radius: 4)
            .opacity(isCurrent ? 1 : OverlayMetrics.dimmedOpacity)
            .scaleEffect(scale, anchor: .trailing)
            .frame(width: width, height: rowHeight, alignment: .trailing)
    }

    private func present(_ new: LyricWindow) {
        let trackID = controller.track?.id
        let kind: LyricTransition = trackID != shownTrackID ? .crossfade : LyricTransition.kind(from: shown, to: new)
        shownTrackID = trackID

        switch kind {
        case .none:
            shown = new
        case .scroll:
            withAnimation(OverlayMetrics.scrollAnimation) { shown = new }
        case .crossfade:
            withAnimation(OverlayMetrics.crossfadeAnimation) {
                generation += 1
                shown = new
            }
        }
    }
}
