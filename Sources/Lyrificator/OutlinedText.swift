import SwiftUI

/// White text with an optional solid black outline, drawn as eight offset black copies
/// behind it. (SwiftUI `Text` has no stroke modifier.)
struct OutlinedText: View {
    let text: String
    let size: CGFloat
    /// Outline thickness in points (before any scaleEffect applied by the caller).
    let outlineWidth: CGFloat
    /// 0 hides the outline, 1 shows it; animatable so the outline can fade in and out.
    var outlineOpacity: Double = 1

    private static let directions: [CGSize] = (0..<8).map { i in
        let angle = Double(i) * .pi / 4
        return CGSize(width: cos(angle), height: sin(angle))
    }

    var body: some View {
        let label = Text(text).font(.system(size: size, weight: .bold))
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                label
                    .foregroundStyle(.black.opacity(outlineOpacity))
                    .offset(x: Self.directions[i].width * outlineWidth,
                            y: Self.directions[i].height * outlineWidth)
            }
            label.foregroundStyle(.white)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}
