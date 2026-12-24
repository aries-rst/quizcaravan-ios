import SwiftUI
import UIKit

enum Page: Equatable { case lang, map, city(Topic), game, result, finds(Topic?), settings, credits }

final class App: ObservableObject {
    let audio = Audio(), meta = Meta()
    private(set) var premium: Premium!
    private(set) var page = Page.map
    private(set) var game: Game?
    private(set) var toastText: String?

    init() {
        let phone = String((Locale.preferredLanguages.first ?? "en").prefix(2)), saved = UserDefaults.standard.string(forKey: "lang")
        Lang.code = saved ?? (["ru", "uz"].contains(phone) ? phone : "en"); if saved == nil { page = .lang }
        premium = Premium(self)
    }
    func changed() { objectWillChange.send() }
    func show(_ p: Page) { page = p; changed() }
    func setLang(_ l: String) { Lang.code = l; UserDefaults.standard.set(l, forKey: "lang"); audio.play("menu_click"); if page == .lang { show(.map) } else { changed() } }
    func toast(_ s: String) { toastText = s; changed(); DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { if self.toastText == s { self.toastText = nil; self.changed() } } }

    func play(_ m: Game.Mode) { audio.play("menu_click"); game = Game(self, m); show(.game) }
    /// every second finished round ends with an interstitial (never with Premium)
    func afterRound(_ then: @escaping () -> Void) { AdManager.afterRound(meta.d.rounds, then) }
    func open(_ url: String) { if let u = URL(string: url) { UIApplication.shared.open(u) } }
    func share(_ text: String) {
        guard let vc = AdManager.topVC() else { return }
        let a = UIActivityViewController(activityItems: [text + "\nhttps://arestilabs.com"], applicationActivities: nil)
        a.popoverPresentationController?.sourceView = vc.view; vc.present(a, animated: true)
    }
}

@main
struct QuizCaravanApp: SwiftUI.App {
    @StateObject private var app = App()
    @Environment(\.scenePhase) private var phase
    var body: some Scene {
        WindowGroup { Root(app: app).onAppear { app.premium.start(); Shots.run(app) } }
            .onChange(of: phase) { p in if p == .active && app.page != .lang { AdManager.start(app) } }
    }
}

struct Root: View {
    @ObservedObject var app: App
    var body: some View {
        ZStack {
            Pal.bg.ignoresSafeArea()
            switch app.page {
            case .lang: LangView(app: app)
            case .map: MapView(app: app)
            case .city(let t): CityView(app: app, topic: t)
            case .game: if let g = app.game { GameView(app: app, g: g).id(ObjectIdentifier(g)) }
            case .result: if let g = app.game { ResultView(app: app, g: g) }
            case .finds(let t): if let t = t { ShelfView(app: app, topic: t) } else { FindsView(app: app) }
            case .settings: SettingsView(app: app)
            case .credits: CreditsView(app: app)
            }
            if let t = app.toastText { Text(t).font(.text(15, 600)).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal, 18).padding(.vertical, 12).background(RoundedRectangle(cornerRadius: 16).fill(Pal.ink)).padding(.horizontal, 30).frame(maxHeight: .infinity, alignment: .bottom).padding(.bottom, 90).allowsHitTesting(false) }
        }.foregroundColor(Pal.ink).preferredColorScheme(app.page == .map ? .dark : app.page == .game ? nil : .light)
    }
}
struct LangView: View {
    @ObservedObject var app: App
    var body: some View {
        VStack(spacing: 14) {
            Camel().frame(width: 150, height: 120)
            Text("Karvon · Караван · Caravan").font(.head(20)).padding(.bottom, 10)
            ForEach(Lang.all, id: \.0) { l in Big(l.1, Pal.ink) { app.setLang(l.0) } }
        }.padding(.horizontal, 48).frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
/// the camel of the caravan
struct Camel: View {
    var body: some View {
        ZStack {
            Svg("M4 34C6 22 12 20 16 20C18 8 26 8 28 18C31 8 39 8 41 20C47 20 50 16 51 6C52 1 60 1 63 5L62 9L57 10C58 22 55 30 46 33L45 52H41L40 35L18 35L14 52H10L11 35L7 40Z", 67, 54).fill(Pal.ink)
            Svg("M17 19h24v7h-24z", 67, 54).fill(Pal.red)
        }.aspectRatio(67 / 54, contentMode: .fit).accessibilityHidden(true)
    }
}
