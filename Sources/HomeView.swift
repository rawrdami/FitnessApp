import SwiftUI

private enum BodySheet: String, Identifiable {
    case weight, water, meal
    var id: String { rawValue }
}

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @State private var selected: StatKind = .strength
    @State private var sessionKind: StatKind?
    @State private var bodySheet: BodySheet?
    @State private var showProfile = false

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    sectionTitle("Fitness")
                    ForEach(StatKind.allCases) { kind in
                        StatCardView(
                            kind: kind,
                            isSelected: selected == kind,
                            onTap: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    selected = kind
                                }
                            },
                            onStart: { sessionKind = kind }
                        )
                    }

                    sectionTitle("Body & Nutrition").padding(.top, 8)
                    bodyCards
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .fullScreenCover(item: $sessionKind) { kind in
            SessionView(kind: kind).environmentObject(store)
        }
        .sheet(item: $bodySheet) { sheet in
            switch sheet {
            case .weight: WeightSheet().environmentObject(store)
            case .water: WaterSheet().environmentObject(store)
            case .meal: MealSheet().environmentObject(store)
            }
        }
        .sheet(isPresented: $showProfile) {
            ProfileSheet().environmentObject(store)
        }
    }

    // MARK: Header

    private var header: some View {
        let status = store.status()
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.name).font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                Text(status.label)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(status.color)
                    .animation(.easeInOut, value: status.label)
            }
            Spacer()
            Button { showProfile = true } label: {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .frame(width: 44, height: 44)
                    .foregroundStyle(.white, Color(hex: 0x6B7280))
                    .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 1.5))
            }
            .accessibilityLabel("Profile")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Theme.header.ignoresSafeArea(edges: .top))
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text).font(.system(size: 16, weight: .medium)).foregroundColor(Theme.sub)
    }

    // MARK: Body & Nutrition

    private var bodyCards: some View {
        VStack(spacing: 12) {
            MetricCard(title: "Weight",
                       subtitle: String(format: "%.1f kg", store.weightKg),
                       color: Theme.body, icon: "scalemass.fill", progress: 1) {
                bodySheet = .weight
            }
            MetricCard(title: "Water",
                       subtitle: "\(store.waterMl) / \(AppStore.waterGoal) ml",
                       color: Theme.water, icon: "drop.fill",
                       progress: Double(store.waterMl) / Double(AppStore.waterGoal)) {
                bodySheet = .water
            }
            MetricCard(title: "Calories",
                       subtitle: "\(store.caloriesToday) / \(AppStore.calorieGoal) kcal",
                       color: Theme.food, icon: "fork.knife",
                       progress: Double(store.caloriesToday) / Double(AppStore.calorieGoal)) {
                bodySheet = .meal
            }
        }
    }
}

struct MetricCard: View {
    let title: String
    let subtitle: String
    let color: Color
    let icon: String
    let progress: Double
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 17, weight: .semibold)).foregroundColor(color)
                    Text(subtitle).font(.system(size: 15)).foregroundColor(.white)
                }
                Spacer()
                RingView(progress: progress, color: color, icon: icon, size: 52)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card))
        }
        .buttonStyle(.plain)
    }
}
