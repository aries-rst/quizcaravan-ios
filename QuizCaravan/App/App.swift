import SwiftUI
import UIKit

enum Page: Equatable { case lang, map, city(Topic), game, result, finds(Topic?), settings, credits
    /// screens with a dark top: the status bar is white there
    var dark: Bool { switch self { case .lang, .map, .city, .game, .result: return true; default: return false } }
}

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
        WindowGroup { Root(app: app).onAppear { app.premium.start(); app.audio.awake(true); Shots.run(app) } }
            .onChange(of: phase) { p in app.audio.awake(p == .active); if p == .active && app.page != .lang { AdManager.start(app) } }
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
        }.foregroundColor(Pal.ink).preferredColorScheme(app.page.dark ? .dark : .light)
    }
}
struct LangView: View {
    @ObservedObject var app: App
    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            ForEach(Lang.all, id: \.0) { l in Big(l.1, Pal.cream, Pal.ink) { app.setLang(l.0) } }
        }.padding(.horizontal, 40).padding(.bottom, 40).frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .top) { VStack(spacing: 6) { Text("Bilim karvoni"); Text("Караван знаний"); Text("Quiz Caravan") }.font(.head(31, bold: true)).foregroundColor(.white).padding(.top, 76).accessibilityElement(children: .combine).accessibilityAddTraits(.isHeader) }
            .background(Painted(art: "hero", top: Color(0x2B1656), bottom: Color(0xE5893F), end: Color(0x9E3F55), under: 310).ignoresSafeArea())
            .overlay(alignment: .topTrailing) { Speaker(app: app).padding(.trailing, 18).padding(.top, 8) }
    }
}
/// the camel of the caravan
struct Camel: View { var body: some View { Art("camel") } }
