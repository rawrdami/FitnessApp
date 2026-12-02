import SwiftUI

struct WeightSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Current weight (kg)") {
                    TextField("e.g. 75.5", text: $text).keyboardType(.decimalPad)
                    Stepper("Adjust by 0.1 kg") {
                        text = format(value + 0.1)
                    } onDecrement: {
                        text = format(value - 0.1)
                    }
                }
                if value < 30 || value > 250 {
                    Text("Enter a weight between 30 and 250 kg.").foregroundColor(Theme.danger)
                }
            }
            .navigationTitle("Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.setWeight(value); haptic(); dismiss()
                    }.disabled(value < 30 || value > 250)
                }
            }
            .onAppear { text = format(store.weightKg) }
        }
        .presentationDetents([.medium])
    }

    private var value: Double { Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    private func format(_ v: Double) -> String { String(format: "%.1f", max(0, v)) }
}

struct WaterSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                RingView(progress: Double(store.waterMl) / Double(AppStore.waterGoal),
                         color: Theme.water, icon: "drop.fill", size: 130)
                Text("\(store.waterMl) / \(AppStore.waterGoal) ml").font(.title3.bold())
                HStack(spacing: 12) {
                    ForEach([250, 500], id: \.self) { ml in
                        Button { store.addWater(ml); haptic() } label: {
                            Text("+\(ml) ml").frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.water.opacity(0.3)))
                        }
                    }
                }
                Button(role: .destructive) { store.addWater(-250) } label: {
                    Text("Undo 250 ml")
                }.disabled(store.waterMl == 0)
                Spacer()
            }
            .padding(20)
            .navigationTitle("Water")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .presentationDetents([.medium])
    }
}

struct MealSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var caloriesText = ""

    private var calories: Int? {
        guard let c = Int(caloriesText), c > 0, c <= 5000 else { return nil }
        return c
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Add meal") {
                    TextField("Name (optional)", text: $name)
                    TextField("Calories", text: $caloriesText).keyboardType(.numberPad)
                    Button("Add") {
                        if let c = calories {
                            store.addMeal(name: name, calories: c)
                            name = ""; caloriesText = ""; haptic()
                        }
                    }.disabled(calories == nil)
                }
                Section("Today · \(store.caloriesToday) kcal") {
                    if store.meals.isEmpty {
                        Text("No meals logged yet.").foregroundColor(.secondary)
                    }
                    ForEach(store.meals) { meal in
                        HStack {
                            Text(meal.name)
                            Spacer()
                            Text("\(meal.calories) kcal").foregroundColor(.secondary)
                        }
                        .swipeActions {
                            Button(role: .destructive) { store.removeMeal(meal) } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Calories")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}

struct ProfileSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") { TextField("Name", text: $store.name) }
                Section {
                    Button("Reset all progress", role: .destructive) { confirmReset = true }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .confirmationDialog("Reset everything?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { store.resetAll(); dismiss() }
                Button("Cancel", role: .cancel) {}
            }
        }
        .presentationDetents([.medium])
    }
}
