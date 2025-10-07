import SwiftUI

struct Counter: Identifiable, Codable {
    var id = UUID()
    var name: String
    var count: Int
    var emoji: String
    var color: String

    var displayColor: Color {
        switch color {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "purple": return .purple
        case "orange": return .orange
        case "pink": return .pink
        case "yellow": return .yellow
        default: return .cyan
        }
    }
}

class CounterStore: ObservableObject {
    @Published var counters: [Counter] = []

    private let saveKey = "CountDailyCounters"

    init() {
        loadCounters()
    }

    func addCounter(_ counter: Counter) {
        counters.append(counter)
        saveCounters()
    }

    func updateCounter(_ counter: Counter) {
        if let index = counters.firstIndex(where: { $0.id == counter.id }) {
            counters[index] = counter
            saveCounters()
        }
    }

    func deleteCounter(at offsets: IndexSet) {
        counters.remove(atOffsets: offsets)
        saveCounters()
    }

    func resetCounter(_ counter: Counter) {
        var updated = counter
        updated.count = 0
        updateCounter(updated)
    }

    private func saveCounters() {
        if let encoded = try? JSONEncoder().encode(counters) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func loadCounters() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([Counter].self, from: data) {
            counters = decoded
        }
    }
}

struct ContentView: View {
    @StateObject private var store = CounterStore()
    @State private var showingAddCounter = false

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.1, green: 0.15, blue: 0.25), Color(red: 0.15, green: 0.1, blue: 0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if store.counters.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "plus.square.dashed")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                        Text("No Counters Yet")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.7))
                        Text("Tap + to create your first counter")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                            ForEach(store.counters) { counter in
                                CounterCard(counter: counter, store: store)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("CountDaily")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddCounter = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                }

                if !store.counters.isEmpty {
                    ToolbarItem(placement: .navigationBarLeading) {
                        EditButton()
                            .foregroundColor(.white)
                    }
                }
            }
            .sheet(isPresented: $showingAddCounter) {
                AddCounterView(store: store)
            }
        }
    }
}

struct CounterCard: View {
    let counter: Counter
    @ObservedObject var store: CounterStore
    @State private var showingEdit = false

    var body: some View {
        VStack(spacing: 15) {
            Text(counter.emoji)
                .font(.system(size: 40))

            Text(counter.name)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)

            Text("\(counter.count)")
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(counter.displayColor)

            HStack(spacing: 10) {
                Button(action: {
                    var updated = counter
                    updated.count -= 1
                    store.updateCounter(updated)
                }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.8))
                }

                Button(action: {
                    var updated = counter
                    updated.count += 1
                    store.updateCounter(updated)
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(counter.displayColor)
                }
            }

            Menu {
                Button(action: { store.resetCounter(counter) }) {
                    Label("Reset to 0", systemImage: "arrow.counterclockwise")
                }

                Button(action: { showingEdit = true }) {
                    Label("Edit", systemImage: "pencil")
                }

                Button(role: .destructive, action: {
                    if let index = store.counters.firstIndex(where: { $0.id == counter.id }) {
                        store.deleteCounter(at: IndexSet(integer: index))
                    }
                }) {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.1))
        .cornerRadius(15)
        .sheet(isPresented: $showingEdit) {
            EditCounterView(counter: counter, store: store)
        }
    }
}

struct AddCounterView: View {
    @ObservedObject var store: CounterStore
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var emoji = "📊"
    @State private var selectedColor = "cyan"

    let emojis = ["📊", "💧", "☕️", "📚", "💪", "🏃", "🎯", "✅", "⭐️", "🔥", "💰", "🍎", "😊", "🧘", "📝"]
    let colors = ["cyan", "blue", "green", "purple", "orange", "pink", "yellow", "red"]

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.1, green: 0.15, blue: 0.25), Color(red: 0.15, green: 0.1, blue: 0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                Form {
                    Section(header: Text("Counter Name")) {
                        TextField("e.g., Water Glasses", text: $name)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.white.opacity(0.1))

                    Section(header: Text("Choose Icon")) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(emojis, id: \.self) { e in
                                    Button(action: { emoji = e }) {
                                        Text(e)
                                            .font(.system(size: 40))
                                            .padding(10)
                                            .background(emoji == e ? Color.white.opacity(0.2) : Color.clear)
                                            .cornerRadius(10)
                                    }
                                }
                            }
                            .padding(.vertical, 5)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.1))

                    Section(header: Text("Choose Color")) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(colors, id: \.self) { c in
                                    Button(action: { selectedColor = c }) {
                                        Circle()
                                            .fill(colorForString(c))
                                            .frame(width: 40, height: 40)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.white, lineWidth: selectedColor == c ? 3 : 0)
                                            )
                                    }
                                }
                            }
                            .padding(.vertical, 5)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.1))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("New Counter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let counter = Counter(name: name, count: 0, emoji: emoji, color: selectedColor)
                        store.addCounter(counter)
                        dismiss()
                    }
                    .foregroundColor(.cyan)
                    .bold()
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    func colorForString(_ str: String) -> Color {
        switch str {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "purple": return .purple
        case "orange": return .orange
        case "pink": return .pink
        case "yellow": return .yellow
        default: return .cyan
        }
    }
}

struct EditCounterView: View {
    let counter: Counter
    @ObservedObject var store: CounterStore
    @Environment(\.dismiss) var dismiss

    @State private var name: String
    @State private var emoji: String
    @State private var selectedColor: String

    let emojis = ["📊", "💧", "☕️", "📚", "💪", "🏃", "🎯", "✅", "⭐️", "🔥", "💰", "🍎", "😊", "🧘", "📝"]
    let colors = ["cyan", "blue", "green", "purple", "orange", "pink", "yellow", "red"]

    init(counter: Counter, store: CounterStore) {
        self.counter = counter
        self.store = store
        _name = State(initialValue: counter.name)
        _emoji = State(initialValue: counter.emoji)
        _selectedColor = State(initialValue: counter.color)
    }

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.1, green: 0.15, blue: 0.25), Color(red: 0.15, green: 0.1, blue: 0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                Form {
                    Section(header: Text("Counter Name")) {
                        TextField("e.g., Water Glasses", text: $name)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.white.opacity(0.1))

                    Section(header: Text("Choose Icon")) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(emojis, id: \.self) { e in
                                    Button(action: { emoji = e }) {
                                        Text(e)
                                            .font(.system(size: 40))
                                            .padding(10)
                                            .background(emoji == e ? Color.white.opacity(0.2) : Color.clear)
                                            .cornerRadius(10)
                                    }
                                }
                            }
                            .padding(.vertical, 5)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.1))

                    Section(header: Text("Choose Color")) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(colors, id: \.self) { c in
                                    Button(action: { selectedColor = c }) {
                                        Circle()
                                            .fill(colorForString(c))
                                            .frame(width: 40, height: 40)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.white, lineWidth: selectedColor == c ? 3 : 0)
                                            )
                                    }
                                }
                            }
                            .padding(.vertical, 5)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.1))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Edit Counter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        var updated = counter
                        updated.name = name
                        updated.emoji = emoji
                        updated.color = selectedColor
                        store.updateCounter(updated)
                        dismiss()
                    }
                    .foregroundColor(.cyan)
                    .bold()
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    func colorForString(_ str: String) -> Color {
        switch str {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "purple": return .purple
        case "orange": return .orange
        case "pink": return .pink
        case "yellow": return .yellow
        default: return .cyan
        }
    }
}

#Preview {
    ContentView()
}
