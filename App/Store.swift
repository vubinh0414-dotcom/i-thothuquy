import Foundation

/// Hàng chờ các đoạn chữ nhận từ Phím tắt. Bản tối thiểu: lưu thành file JSON trong máy.
struct PendingItem: Codable, Identifiable {
    var id = UUID()
    var text: String
    var date: Date
}

enum Store {
    private static var url: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("pending.json")
    }

    static func load() -> [PendingItem] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        return (try? dec.decode([PendingItem].self, from: data)) ?? []
    }

    static func append(_ text: String) {
        var all = load()
        all.insert(PendingItem(text: text, date: Date()), at: 0)
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        if let data = try? enc.encode(all) {
            try? data.write(to: url, options: .atomic)
        }
    }

    static func clear() {
        try? FileManager.default.removeItem(at: url)
    }
}
