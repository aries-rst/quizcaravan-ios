import Foundation

/// Opens a chosen screen for the pictures made by the GitHub build: launch with "-shot map_ru". Debug builds only.
enum Shots {
    #if DEBUG
    private static let name = UserDefaults.standard.string(forKey: "shot")
    #else
    private static let name: String? = nil
    #endif
    static var active: Bool { name != nil }
    /// "vol": the volume sliders over the map
    static var volume: Bool { name?.hasPrefix("vol") == true }
    static func run(_ app: App) {
        #if DEBUG
        guard let s = name else { return }
        let x = s.split(separator: "_").map(String.init); if x.count < 2 { return }
        app.setLang(x[1])
        if x[0] == "lang" { app.show(.lang); return }
        app.meta.edit { d in
            d = Save(); d.points = 1240; d.streak = 4; d.hints = 6; var r = Rnd(7)
            for (i, t) in Topic.allCases.enumerated() { for l in 0..<max(1, 6 - i / 2) { d.stars["\(t.rawValue):\(l)"] = [3, 2, 3, 3, 1, 2][(l + i) % 6]; for k in Quiz.levels(t)[l].items where r.next() % 4 > 0 { d.found.insert(k.id) } } }
        }
        app.show(.map)
        func q(_ t: Topic, _ l: Int, _ n: Int, _ then: (Game) -> Void = { _ in }) { app.play(.level(t, l)); if let g = app.game { g.jump(g.asks.indices.first { $0 >= n && g.asks[$0].item.img != nil } ?? n); then(g) } }
        let last = x.last == "a"
        func end(_ g: Game) { if last { g.answer(g.ask.topic == .truelie ? (g.ask.item.v == true ? 1 : 0) : g.ask.right) } }
        if let t = Topic(rawValue: x[0]) { q(t, x.count > 2 ? (Int(x[2]) ?? 0) : 0, 2) { g in if t == .sea || t == .movies { g.more() }; if x.contains("b") { g.answer((g.ask.right + 1) % 4) } else { end(g) } }; return }
        switch x[0] {
        case "city": app.show(.city(.dogs))
        case "finds": app.show(.finds(nil))
        case "shelf": app.show(.finds(.animals))
        case "settings": app.show(.settings)
        case "credits": app.show(.credits)
        case "result": q(.sea, 0, 0); if let g = app.game { while app.page == .game { g.answer(g.ask.right); g.next() } }
        default: break
        }
        #endif
    }
}
