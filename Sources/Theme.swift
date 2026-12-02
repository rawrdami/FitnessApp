import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}

enum Theme {
    static let header = Color(hex: 0x0A0B0D)
    static let background = Color(hex: 0x2A3037)
    static let card = Color(hex: 0x141518)
    static let sub = Color.white.opacity(0.72)

    static let healthy = Color(hex: 0x3DDC84)
    static let warning = Color(hex: 0xFFB020)
    static let danger = Color(hex: 0xFF5C5C)

    static let strength = Color(hex: 0xF0A6C8)
    static let cardio = Color(hex: 0x7FD6C8)
    static let focus = Color(hex: 0xC9A6FF)
    static let body = Color(hex: 0x8EC5FF)
    static let water = Color(hex: 0x5CC8FF)
    static let food = Color(hex: 0xFFC46B)
}

/// Circular progress ring with an icon in the middle.
struct RingView: View {
    var progress: Double
    var color: Color
    var icon: String
    var size: CGFloat = 54

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.14), lineWidth: 5)
            Circle()
                .trim(from: 0, to: max(0.02, min(progress, 1)))
                .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.6), value: progress)
            Image(systemName: icon)
                .font(.system(size: size * 0.34, weight: .bold))
                .foregroundColor(color)
        }
        .frame(width: size, height: size)
    }
}

func haptic(_ type: UINotificationFeedbackGenerator.FeedbackType = .success) {
    UINotificationFeedbackGenerator().notificationOccurred(type)
}
