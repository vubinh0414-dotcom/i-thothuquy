import SwiftUI

struct ContentView: View {
    @State private var items: [PendingItem] = Store.load()
    @Environment(\.scenePhase) private var phase

    var body: some View {
        NavigationStack {
            List {
                Section("Đã nhận \(items.count) tin") {
                    ForEach(items) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.text).font(.callout)
                            Text(item.date.formatted(date: .abbreviated, time: .standard))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Thỏ thủ quỹ")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Tải lại") { items = Store.load() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Xóa hết", role: .destructive) { Store.clear(); items = [] }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Thêm thử") { Store.append("TEST +285,000VND"); items = Store.load() }
                }
            }
            .onChange(of: phase) { _, newPhase in
                if newPhase == .active { items = Store.load() }
            }
        }
    }
}
