import SwiftUI

class TodoStore: ObservableObject {
    @Published var items: [TodoItem] = [] {
        didSet { save() }
    }

    private let saveKey = "todo_items"

    init() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) {
            items = decoded
        }
    }

    func add(_ title: String) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        items.append(TodoItem(title: title))
    }

    func toggle(_ item: TodoItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isCompleted.toggle()
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }

    private func save() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
}

struct ContentView: View {
    @StateObject private var store = TodoStore()
    @State private var showingAddSheet = false

    var pendingItems: [TodoItem] { store.items.filter { !$0.isCompleted } }
    var completedItems: [TodoItem] { store.items.filter { $0.isCompleted } }

    var body: some View {
        NavigationStack {
            List {
                if !pendingItems.isEmpty {
                    Section("To Do") {
                        ForEach(pendingItems) { item in
                            TodoRowView(item: item) { store.toggle(item) }
                        }
                        .onDelete { offsets in
                            let ids = offsets.map { pendingItems[$0].id }
                            store.items.removeAll { ids.contains($0.id) }
                        }
                    }
                }

                if !completedItems.isEmpty {
                    Section("Completed") {
                        ForEach(completedItems) { item in
                            TodoRowView(item: item) { store.toggle(item) }
                        }
                        .onDelete { offsets in
                            let ids = offsets.map { completedItems[$0].id }
                            store.items.removeAll { ids.contains($0.id) }
                        }
                    }
                }

                if store.items.isEmpty {
                    ContentUnavailableView(
                        "No Tasks",
                        systemImage: "checklist",
                        description: Text("Tap + to add your first task.")
                    )
                }
            }
            .navigationTitle("To Do")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                if !store.items.isEmpty {
                    ToolbarItem(placement: .navigationBarLeading) {
                        EditButton()
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddTodoView { title in
                    store.add(title)
                }
            }
        }
    }
}

struct TodoRowView: View {
    let item: TodoItem
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isCompleted ? .green : .secondary)
                    .font(.title3)
                Text(item.title)
                    .strikethrough(item.isCompleted)
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
                Spacer()
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}
