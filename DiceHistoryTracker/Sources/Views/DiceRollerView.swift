import SwiftUI

struct DiceRollerView: View {
    @EnvironmentObject var diceStore: DiceStore
    @State private var isRolling: Bool = false
    @State private var diceRotation: Double = 0
    @State private var showingModifierSheet: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                diceDisplay

                resultDisplay

                Spacer()

                diceTypeSelector

                rollControls

                Spacer()
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Dice Roller")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingModifierSheet = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
            }
            .sheet(isPresented: $showingModifierSheet) {
                ModifierSheet()
            }
        }
    }

    private var diceDisplay: some View {
        ZStack {
            ForEach(0..<min(diceStore.rollCount, 5), id: \.self) { index in
                DiceShapeView(
                    diceType: diceStore.selectedDiceType,
                    isRolling: isRolling,
                    offset: CGFloat(index) * 15
                )
            }
        }
        .frame(width: 180, height: 180)
    }

    private var resultDisplay: some View {
        VStack(spacing: 8) {
            if let roll = diceStore.lastRoll {
                Text("\(roll.totalResult)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundColor(resultColor(for: roll))
                    .shadow(color: resultColor(for: roll).opacity(0.5), radius: 10)
                    .scaleEffect(isRolling ? 1.2 : 1.0)

                HStack(spacing: 8) {
                    Text("\(diceStore.selectedDiceType.displayName)")
                        .font(.subheadline)
                        .foregroundColor(.gray)

                    if roll.modifier != 0 {
                        Text(roll.modifier > 0 ? "+\(roll.modifier)" : "\(roll.modifier)")
                            .font(.subheadline)
                            .foregroundColor(.orange)
                    }
                }

                if roll.isCriticalSuccess {
                    Text("CRITICAL SUCCESS!")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.yellow)
                } else if roll.isCriticalFail {
                    Text("CRITICAL FAIL!")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
            } else {
                Text("?")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundColor(.gray.opacity(0.5))
            }
        }
        .animation(.spring(response: 0.3), value: diceStore.lastRoll?.result)
    }

    private var diceTypeSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(DiceType.allCases) { diceType in
                    DiceTypeButton(
                        diceType: diceType,
                        isSelected: diceStore.selectedDiceType == diceType
                    ) {
                        diceStore.selectedDiceType = diceType
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var rollControls: some View {
        VStack(spacing: 16) {
            HStack(spacing: 24) {
                VStack {
                    Text("Count")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Stepper("\(diceStore.rollCount)", value: $diceStore.rollCount, in: 1...10)
                        .labelsHidden()
                    Text("\(diceStore.rollCount)")
                        .font(.title2)
                        .fontWeight(.semibold)
                }

                if diceStore.modifier != 0 {
                    VStack {
                        Text("Modifier")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text(diceStore.modifier > 0 ? "+\(diceStore.modifier)" : "\(diceStore.modifier)")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.orange)
                    }
                }
            }

            Button {
                performRoll()
            } label: {
                HStack {
                    Image(systemName: "dice.fill")
                    Text("ROLL")
                        .fontWeight(.bold)
                }
                .font(.title2)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        colors: [Color.purple, Color.blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: .purple.opacity(0.4), radius: 8, y: 4)
            }
            .disabled(isRolling)
        }
        .padding(.horizontal)
    }

    private func performRoll() {
        isRolling = true
        diceRotation += 360

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            diceStore.rollDice()
            isRolling = false
        }
    }

    private func resultColor(for roll: DiceRoll) -> Color {
        if roll.isCriticalSuccess {
            return .yellow
        } else if roll.isCriticalFail {
            return .red
        } else {
            return .white
        }
    }
}

struct DiceTypeButton: View {
    let diceType: DiceType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(diceType.emoji)
                    .font(.title)
                Text(diceType.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : .gray)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.purple : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.purple : Color.gray.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
}

struct DiceShapeView: View {
    let diceType: DiceType
    let isRolling: Bool
    let offset: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [Color.purple.opacity(0.8), Color.blue.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 100 + offset, height: 100 + offset)

            Text(diceType.emoji)
                .font(.system(size: 40 + offset/2))
        }
        .rotationEffect(.degrees(isRolling ? 360 : 0))
        .animation(.easeInOut(duration: 0.5), value: isRolling)
    }
}

struct ModifierSheet: View {
    @EnvironmentObject var diceStore: DiceStore
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Modifier")
                    .font(.title)
                    .fontWeight(.bold)

                Text(diceStore.modifier > 0 ? "+\(diceStore.modifier)" : "\(diceStore.modifier)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.orange)

                Slider(value: Binding(
                    get: { Double(diceStore.modifier) },
                    set: { diceStore.modifier = Int($0) }
                ), in: -20...20, step: 1)
                .padding(.horizontal)

                HStack {
                    Button("Clear") {
                        diceStore.modifier = 0
                    }
                    .foregroundColor(.red)

                    Spacer()

                    Button("+5") {
                        diceStore.modifier = min(diceStore.modifier + 5, 20)
                    }

                    Button("-5") {
                        diceStore.modifier = max(diceStore.modifier - 5, -20)
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding()
            .navigationTitle("Set Modifier")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
