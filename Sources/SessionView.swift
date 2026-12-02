import SwiftUI

struct SessionView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let kind: StatKind

    private let options = [1, 5, 10, 15, 20]
    @State private var minutes = 5
    @State private var endDate: Date?
    @State private var total: TimeInterval = 0
    @State private var finished = false
    @State private var leveledUp = false
    @State private var confirmCancel = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 28) {
                HStack {
                    Button {
                        if endDate != nil { confirmCancel = true } else { dismiss() }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    Spacer()
                }
                Text(kind.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(kind.color)

                if finished {
                    resultView
                } else if let end = endDate {
                    runningView(end: end)
                } else {
                    setupView
                }
                Spacer()
            }
            .padding(20)
        }
        .confirmationDialog("Stop this session?", isPresented: $confirmCancel, titleVisibility: .visible) {
            Button("Stop without progress", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        }
        .interactiveDismissDisabled(endDate != nil && !finished)
    }

    // MARK: States

    private var setupView: some View {
        VStack(spacing: 24) {
            RingView(progress: store.state(kind).progress, color: kind.color, icon: kind.icon, size: 120)
            Text("Choose duration").foregroundColor(Theme.sub)
            HStack(spacing: 10) {
                ForEach(options, id: \.self) { m in
                    Button { minutes = m } label: {
                        Text("\(m)m")
                            .font(.system(size: 15, weight: .semibold))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .foregroundColor(minutes == m ? .black : .white)
                            .background(Capsule().fill(minutes == m ? kind.color : Theme.card))
                    }
                }
            }
            Button {
                total = TimeInterval(minutes * 60)
                endDate = Date().addingTimeInterval(total)
                haptic(.success)
            } label: {
                Text("\(kind.verb) for \(minutes) min")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(kind.color))
            }
        }
    }

    private func runningView(end: Date) -> some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { ctx in
            let left = max(0, end.timeIntervalSince(ctx.date))
            let progress = total > 0 ? 1 - left / total : 1
            VStack(spacing: 24) {
                ZStack {
                    RingView(progress: progress, color: kind.color, icon: kind.icon, size: 220)
                    Text(timeString(left))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.white)
                        .offset(y: 70)
                }
                Text("Stay with it…").foregroundColor(Theme.sub)
            }
            .onChange(of: left <= 0) { done in
                if done { finish() }
            }
            .onAppear { if left <= 0 { finish() } }
        }
    }

    private var resultView: some View {
        VStack(spacing: 18) {
            Image(systemName: leveledUp ? "star.circle.fill" : "checkmark.circle.fill")
                .font(.system(size: 90))
                .foregroundColor(kind.color)
                .scaleEffect(leveledUp ? 1.1 : 1)
                .transition(.scale)
            Text(leveledUp ? "Level up!" : "Session complete")
                .font(.system(size: 26, weight: .bold)).foregroundColor(.white)
            Text("\(kind.title) is now level \(store.state(kind).level)/\(AppStore.maxLevel)")
                .foregroundColor(Theme.sub)
            Button { dismiss() } label: {
                Text("Done")
                    .font(.system(size: 17, weight: .bold)).foregroundColor(.black)
                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(kind.color))
            }
        }
    }

    // MARK: Helpers

    private func finish() {
        guard !finished else { return }
        leveledUp = store.completeSession(kind, minutes: minutes)
        haptic(.success)
        withAnimation(.spring()) { finished = true }
    }

    private func timeString(_ t: TimeInterval) -> String {
        let s = Int(ceil(t))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }
}
