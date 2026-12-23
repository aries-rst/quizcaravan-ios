import SwiftUI

/// One round: a level of a city, the task of the day or a mixed trip
final class Game: ObservableObject {
    enum Mode: Equatable { case level(Topic, Int), daily, mixed }
    let mode: Mode, asks: [Quiz.Ask]
    private unowned let app: App
    @Published private(set) var i = 0
    /// the chosen answer; true or false: 1 = true, 0 = false
    @Published private(set) var picked: Int?
    @Published private(set) var hidden = Set<Int>()
    /// the sea: air spent; the movies: extra roles opened
    @Published private(set) var used = 0
    private(set) var right = 0, gained = 0, fresh = 0, last = 0, run = 0, stars = 0, bonus = 0

    init(_ app: App, _ m: Mode) {
        self.app = app; mode = m
        switch m {
        case .level(let t, let l): asks = Quiz.level(t, l)
        case .daily: asks = Quiz.mix(UInt64(Meta.day().replacingOccurrences(of: "-", with: "")) ?? 1)
        case .mixed: asks = Quiz.mix(.random(in: 1 ... .max))
        }
    }
    var ask: Quiz.Ask { asks[i] }
    var good: Bool { ask.topic == .truelie ? (picked == 1) == (ask.item.v ?? false) : picked == ask.right }
    var title: String {
        switch mode {
        case .level(let t, let l): return "\(t.name). \(l + 1)"
        case .daily: return L("Задание дня", "Task of the Day", "Kun topshirig'i")
        case .mixed: return L("Смешанный путь", "Mixed Trip", "Aralash yo'l")
        }
    }
    /// what a right answer gives now
    var worth: Int { ask.topic == .sea ? 6 - used : ask.topic == .movies ? 6 - 2 * used : 4 }
    func answer(_ k: Int) {
        guard picked == nil, !hidden.contains(k) else { return }
        let w = worth; withAnimation(.easeOut(duration: 0.25)) { picked = k }
        if good {
            right += 1; run += 1; last = w; app.audio.play(run % 5 == 0 ? "streak" : "correct"); UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if !app.meta.d.found.contains(ask.id) { fresh += 1 }
            app.meta.edit { $0.points += w; $0.found.insert(ask.id) }
        } else { run = 0; last = -min(2, app.meta.d.points); app.audio.play("wrong"); UINotificationFeedbackGenerator().notificationOccurred(.warning); app.meta.edit { $0.points = max(0, $0.points - 2) } }
        gained += last
    }
    func more() { guard picked == nil, used < (ask.topic == .sea ? 3 : 2) else { return }; app.audio.play("menu_click"); withAnimation { used += 1 } }
    var canHint: Bool { picked == nil && hidden.isEmpty && ask.options.count == 4 }
    func hint() {
        guard canHint else { return }
        if !app.premium.active { if app.meta.d.hints == 0 { return }; app.meta.edit { $0.hints -= 1 } }
        app.audio.play("menu_click"); withAnimation { hidden = Set(ask.options.indices.filter { !ask.options[$0].right }.shuffled().prefix(2)) }
    }
    func next() {
        app.audio.play("menu_click")
        if i + 1 < asks.count { i += 1; picked = nil; hidden = []; used = 0 } else { finish() }
    }
    private func finish() {
        let p = Double(right) / Double(asks.count); stars = p >= 0.9 ? 3 : p >= 0.65 ? 2 : p >= 0.4 ? 1 : 0
        app.meta.edit { d in
            d.rounds += 1
            if case .level(let t, let l) = mode {
                let k = "\(t.rawValue):\(l)", old = d.stars[k] ?? 0
                if stars > old { d.stars[k] = stars }; if stars == 3 && old < 3 { d.hints += 1; bonus = 1 }
            }
            if mode == .daily && d.daily != Meta.day() { d.streak = d.daily == Meta.day(-1) ? d.streak + 1 : 1; d.daily = Meta.day(); d.points += 20; d.hints += 1; bonus = 1; gained += 20 }
        }
        app.audio.play(stars > 0 ? "round_complete" : "game_over"); app.show(.result)
    }
    #if DEBUG
    func jump(_ n: Int) { i = min(n, asks.count - 1) }
    #endif
}
