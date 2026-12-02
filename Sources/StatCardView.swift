import SwiftUI

struct StatCardView: View {
    @EnvironmentObject var store: AppStore
    let kind: StatKind
    let isSelected: Bool
    let onTap: () -> Void
    let onStart: () -> Void

    var body: some View {
        let state = store.state(kind)
        let maxed = store.isMaxed(kind)

        VStack(spacing: 12) {
            Button(action: onTap) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(kind.title)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(kind.color)
                        Text(maxed ? "Level \(state.level)/\(AppStore.maxLevel) · MAX"
                                   : "Level \(state.level)/\(AppStore.maxLevel)")
                            .font(.system(size: 15))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    RingView(progress: state.progress, color: kind.color, icon: kind.icon)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isSelected {
                windowBar
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(isSelected ? 0.9 : 0), lineWidth: 1.5)
        )
    }

    private var windowBar: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let progress = store.windowProgress(kind, at: context.date)
            let ready = progress >= 1

            Button {
                guard ready else { haptic(.warning); return }
                onStart()
            } label: {
                VStack(spacing: 8) {
                    HStack {
                        Text(ready ? "Workout window open" : "Workout window")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        if ready {
                            Label("Start", systemImage: "play.fill")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 10).padding(.vertical, 4)
                                .background(Capsule().fill(kind.color))
                        } else {
                            HStack(spacing: 6) {
                                Text(store.remainingText(kind, at: context.date))
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(Theme.sub)
                                Image(systemName: "hourglass")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.black.opacity(0.55))
                            Capsule()
                                .fill(kind.color.opacity(0.85))
                                .frame(width: geo.size.width * progress)
                                .animation(.linear(duration: 1), value: progress)
                        }
                    }
                    .frame(height: 8)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 10).fill(kind.color.opacity(0.28)))
            }
            .buttonStyle(.plain)
        }
    }
}
