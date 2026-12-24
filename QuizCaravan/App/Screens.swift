import SwiftUI

// MARK: the map with the cities
struct MapView: View {
    @ObservedObject var app: App
    // the same numbers as in tools/art.py: the road is drawn there
    private let step: CGFloat = 158, topPad: CGFloat = 92, roadH: CGFloat = 1890
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, k = w / 430, all = Topic.allCases, safe = g.safeAreaInsets.top
            ZStack(alignment: .top) {
                VStack(spacing: 0) { Color(0x2B1656); Color(0x170F3A) }
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ZStack(alignment: .top) {
                            Art("hero").frame(width: w, height: w * 420 / 430).padding(.top, safe)
                            Color(0x2B1656).frame(height: safe + 1)
                            top.padding(.top, safe + 6)
                        }
                        tasks.padding(.horizontal, 18).padding(.vertical, 6).frame(maxWidth: .infinity).background(Color(0xE5893F))
                        ZStack(alignment: .topLeading) {
                            Art("road").frame(width: w, height: roadH * k)
                            ForEach(Array(all.enumerated()), id: \.1) { i, t in stop(t, k).frame(width: 190).position(x: w * (i % 2 == 0 ? 0.27 : 0.73), y: (topPad + CGFloat(i) * step) * k + 20) }
                        }.frame(width: w, height: roadH * k)
                    }
                }
                // keeps the clock readable while the map scrolls under it
                LinearGradient(colors: [Color(0x2B1656), Color(0x2B1656).opacity(0.85), Color(0x2B1656).opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: safe + 12).allowsHitTesting(false)
            }.ignoresSafeArea()
        }.onAppear { AdManager.start(app) }
    }
    private var top: some View {
        let m = app.meta
        return VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 1) { Text(L("Караван знаний", "Quiz Caravan", "Bilim karvoni")).font(.head(29, bold: true)).lineLimit(1).minimumScaleFactor(0.7).accessibilityAddTraits(.isHeader); Text(m.rank).font(.text(15, 500)).foregroundColor(Pal.sun) }
                Spacer(); Speaker(app: app, bg: .white.opacity(0.18)); Round(icon: Ico.tune, label: L("Настройки", "Settings", "Sozlamalar"), bg: .white.opacity(0.18), ink: .white) { app.audio.play("menu_click"); app.show(.settings) }
            }
            HStack(spacing: 8) {
                stat("\(m.d.points)", plural(m.d.points, L("очко", "point", "ochko"), L("очка", "points", "ochko"), L("очков", "points", "ochko")))
                stat("\(m.allStars)", plural(m.allStars, L("звезда", "star", "yulduz"), L("звезды", "stars", "yulduz"), L("звёзд", "stars", "yulduz")))
                Button { app.audio.play("menu_click"); app.show(.finds(nil)) } label: { stat("\(m.d.found.count)", plural(m.d.found.count, L("находка", "find", "topilma"), L("находки", "finds", "topilma"), L("находок", "finds", "topilma")), link: true) }.buttonStyle(Press())
            }
        }.foregroundColor(.white).padding(.horizontal, 18)
    }
    private func stat(_ n: String, _ s: String, link: Bool = false) -> some View {
        HStack(spacing: 4) { VStack(alignment: .leading, spacing: 0) { Text(n).font(.head(20, bold: true)); Text(s).font(.text(13)).foregroundColor(Pal.headInk) }.lineLimit(1).minimumScaleFactor(0.7); Spacer(minLength: 0); if link { Icon(Ico.next, 16, .white) } }
            .padding(.horizontal, 12).padding(.vertical, 8).background(RoundedRectangle(cornerRadius: 16).fill(Color(0x2A1747).opacity(0.55))).overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.white.opacity(0.22), lineWidth: 1)).accessibilityElement(children: .combine)
    }
    private var tasks: some View {
        let m = app.meta
        return HStack(spacing: 12) {
            task(L("Задание дня", "Task of the Day", "Kun topshirig'i"), m.dailyDone ? L("Пройдено. Дней подряд: \(m.d.streak)", "Done. Days in a row: \(m.d.streak)", "Bajarildi. Ketma-ket kun: \(m.d.streak)") : L("10 вопросов, +20 очков", "10 questions, +20 points", "10 savol, +20 ochko"), Pal.sun, Color(0x3A1A08)) { app.play(.daily) }
            task(L("Смешанный путь", "Mixed Trip", "Aralash yo'l"), L("Вопросы из разных городов", "Questions from different cities", "Turli shaharlardan savollar"), Color(0x0C6F78), .white) { app.play(.mixed) }
        }
    }
    private func task(_ t: String, _ s: String, _ bg: Color, _ ink: Color, _ tap: @escaping () -> Void) -> some View {
        Button(action: tap) { VStack(alignment: .leading, spacing: 3) { Text(t).font(.head(17, bold: true)).lineLimit(1).minimumScaleFactor(0.7); Text(s).font(.text(13, 500)).lineLimit(2).multilineTextAlignment(.leading).minimumScaleFactor(0.85); Spacer(minLength: 0) }.foregroundColor(ink).frame(maxWidth: .infinity, alignment: .leading).frame(height: 60).padding(.horizontal, 14).padding(.vertical, 11).background(Slab(bg: bg, r: 20)).padding(.bottom, 4) }.buttonStyle(Press())
    }
    private func stop(_ t: Topic, _ k: CGFloat) -> some View {
        let got = app.meta.stars(t), of = Quiz.levels(t).count * 3
        return Button { app.audio.play("menu_click"); app.show(.city(t)) } label: {
            VStack(spacing: -8) {
                Badge(t).frame(width: 112 * k)
                HStack(spacing: 7) { Text(t.name).font(.head(15)).foregroundColor(Pal.ink).minimumScaleFactor(0.7); HStack(spacing: 2) { Svg(Ico.star).fill(Pal.gold).frame(width: 12, height: 12); Text("\(got)/\(of)").font(.text(12, 600)).foregroundColor(Pal.grey) } }.lineLimit(1).padding(.horizontal, 12).padding(.vertical, 7).background(Slab(bg: Pal.cream, r: 14))
            }
        }.buttonStyle(Press()).accessibilityLabel(t.name).accessibilityValue("\(got) / \(of)")
    }
}

/// round corners at the bottom only
struct RoundedCorner: Shape { let r: CGFloat; init(_ r: CGFloat) { self.r = r }; func path(in b: CGRect) -> Path { Path(UIBezierPath(roundedRect: b, byRoundingCorners: [.bottomLeft, .bottomRight], cornerRadii: CGSize(width: r, height: r)).cgPath) } }

// MARK: a city and its levels
struct CityView: View {
    @ObservedObject var app: App
    let topic: Topic
    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    head
                    LazyVStack(spacing: 13) { ForEach(Quiz.levels(topic).indices, id: \.self) { row($0) } }.padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 24)
                }
            }.overlay(alignment: .top) { Color.clear.frame(height: 0).frame(maxWidth: .infinity).background(Color(topic.color).ignoresSafeArea(edges: .top)) }
            AdBanner(app: app)
        }.background(Pal.bg.ignoresSafeArea())
    }
    private var head: some View {
        let got = app.meta.stars(topic), of = Quiz.levels(topic).count * 3
        return HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 10) { Round(icon: Ico.back, label: L("Назад", "Back", "Orqaga"), bg: .white.opacity(0.2), ink: .white) { app.audio.play("menu_click"); app.show(.map) }; Speaker(app: app) }.padding(.bottom, 4)
                Text(topic.name).font(.head(28, bold: true)).lineLimit(2).minimumScaleFactor(0.7).accessibilityAddTraits(.isHeader)
                Text(topic.how).font(.text(15)).fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) { Svg(Ico.star).fill(Pal.sun).frame(width: 16, height: 16); Text("\(got) / \(of)").font(.text(14, 600)); Bar(v: Double(got) / Double(max(of, 1)), color: Pal.sun, back: .white.opacity(0.25)) }.padding(.top, 3).accessibilityElement(children: .combine)
            }
            Badge(topic).frame(width: 136).padding(.top, 14)
        }.foregroundColor(.white).padding(.horizontal, 18).padding(.top, 8).padding(.bottom, 20).background(topic.tiles.clipShape(RoundedCorner(30))).background(alignment: .top) { Color(topic.color).frame(height: 700).offset(y: -690) }
    }
    private func row(_ l: Int) -> some View {
        let lv = Quiz.levels(topic)[l], open = app.meta.isOpen(topic, l), s = app.meta.stars(topic, l)
        return Button { if open { app.play(.level(topic, l)) } else { app.toast(L("Сначала получите звезду на уровне \(l)", "First earn a star on level \(l)", "Avval \(l)-bosqichda yulduz oling")) } } label: {
            HStack(spacing: 14) {
                cover(lv, l, open)
                VStack(alignment: .leading, spacing: 3) {
                    Text(tr(lv.t)).font(.text(17, 600)).multilineTextAlignment(.leading).foregroundColor(open ? Pal.ink : Pal.grey)
                    HStack(spacing: 8) { Text(L("Вопросов: \(lv.items.count)", "Questions: \(lv.items.count)", "Savollar: \(lv.items.count)")).font(.text(13)).foregroundColor(Pal.grey); Spacer(minLength: 0); if open { Stars(n: s, size: 18, off: Pal.line) } }
                }
            }.padding(10).background(Slab(bg: open ? .white : Color(0xF7EAD6), r: 22, edge: open ? 0.14 : 0.07)).padding(.bottom, 4)
        }.buttonStyle(Press())
    }
    /// a picture from the level (the sea stays blurred), or a plate with the number
    private func cover(_ lv: Level, _ l: Int, _ open: Bool) -> some View {
        let pic = [.authors, .truelie, .movies].contains(topic) ? nil : lv.items.first?.img, plain = [.flags, .capitals, .weapons].contains(topic)
        return ZStack {
            if let p = pic { Color.white; Pic(topic: topic, name: p, fill: true).padding(plain ? 6 : 0).blur(radius: topic == .sea ? 5 : 0).saturation(open ? 1 : 0).opacity(open ? 1 : 0.35) } else { topic.tiles.opacity(open ? 1 : 0.3) }
            if !open { Circle().fill(Pal.ink.opacity(0.8)).frame(width: 34, height: 34); Icon(Ico.lock, 19, .white) } else if pic == nil { Text("\(l + 1)").font(.head(28, bold: true)).foregroundColor(.white) }
        }.frame(width: 72, height: 72).clipShape(RoundedRectangle(cornerRadius: 15)).overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(Pal.line, lineWidth: 1.5))
            .overlay(alignment: .topLeading) { if open && pic != nil { Text("\(l + 1)").font(.head(13, bold: true)).foregroundColor(.white).frame(width: 25, height: 25).background(Circle().fill(Color(topic.color))).overlay(Circle().strokeBorder(.white, lineWidth: 2)).offset(x: -5, y: -5) } }
    }
}

// MARK: the end of a round
struct ResultView: View {
    @ObservedObject var app: App
    let g: Game
    private var level: (Topic, Int)? { if case .level(let t, let l) = g.mode { return (t, l) }; return nil }
    @State private var shown = Shots.active
    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    HStack(alignment: .bottom, spacing: 8) { ForEach(0..<3, id: \.self) { i in Svg(Ico.star).fill(i < g.stars ? Pal.sun : .white.opacity(0.18)).frame(width: i == 1 ? 96 : 68, height: i == 1 ? 96 : 68).shadow(color: i < g.stars ? Pal.sun.opacity(0.6) : .clear, radius: 14).offset(y: i == 1 ? -14 : 0).scaleEffect(shown ? 1 : 0.2).opacity(shown ? 1 : 0).animation(.spring(response: 0.45, dampingFraction: 0.55).delay(0.15 + 0.18 * Double(i)), value: shown) } }.padding(.top, 40).accessibilityElement().accessibilityLabel("\(g.stars) / 3")
                    Text(g.stars == 3 ? L("Блестяще!", "Brilliant!", "Ajoyib!") : g.stars > 0 ? L("Караван идёт дальше", "The caravan moves on", "Karvon yo'lda davom etadi") : L("Нужен ещё один заход", "One more try is needed", "Yana bir urinish kerak")).font(.head(29, bold: true)).multilineTextAlignment(.center)
                    Text(g.title).font(.text(16, 500)).foregroundColor(Pal.headInk).padding(.top, -10)
                    VStack(spacing: 0) {
                        line(L("Верных ответов", "Right answers", "To'g'ri javoblar"), "\(g.right) / \(g.asks.count)"); sep
                        line(L("Очки", "Points", "Ochkolar"), (g.gained >= 0 ? "+" : "−") + "\(abs(g.gained))"); sep
                        line(L("Новые находки", "New finds", "Yangi topilmalar"), "\(g.fresh)")
                        if g.bonus > 0 { sep; line(L("Подсказка в подарок", "A free hint", "Sovg'a yordam"), "+1") }
                    }.foregroundColor(Pal.ink).background(Slab(bg: Pal.cream, r: 24))
                    if g.stars == 0 && level != nil { Text(L("Звезда даётся за 40% верных ответов, три звезды за 90%.", "One star takes 40% of right answers, three stars take 90%.", "Bir yulduz uchun 40%, uch yulduz uchun 90% to'g'ri javob kerak.")).font(.text(14)).foregroundColor(Pal.headInk).multilineTextAlignment(.center) }
                }.padding(.horizontal, 24).padding(.bottom, 12)
            }
            VStack(spacing: 8) {
                if let (t, l) = level, g.stars > 0, l + 1 < Quiz.levels(t).count { Big(L("Следующий уровень", "Next level", "Keyingi bosqich"), Pal.sun, Pal.ink) { go { app.play(.level(t, l + 1)) } } }
                HStack(spacing: 10) {
                    if g.mode != .daily { Big(g.mode == .mixed ? L("Ещё раз", "Again", "Yana") : L("Повторить", "Repeat", "Takrorlash"), .white, Pal.ink) { go { app.play(g.mode) } } }
                    Big(L("К карте", "To the map", "Xaritaga"), Color(0x7A46B8)) { go { if let (t, _) = level { app.show(.city(t)) } else { app.show(.map) } } }
                }
                Button { app.share(L("Мой результат в «Караване знаний»: \(g.title), \(g.right) из \(g.asks.count)", "My result in Quiz Caravan: \(g.title), \(g.right) of \(g.asks.count)", "«Bilim karvoni»dagi natijam: \(g.title), \(g.asks.count) tadan \(g.right) ta")) } label: { Text(L("Поделиться результатом", "Share the result", "Natijani ulashish")).font(.text(16, 600)).frame(maxWidth: .infinity, minHeight: 44) }
            }.padding(.horizontal, 20).padding(.top, 8)
            AdBanner(app: app)
        }.foregroundColor(.white).background(Painted(art: "night", top: Color(0x0E0B33), bottom: Color(0x3F2162), end: Color(0x2A1450), under: 270).ignoresSafeArea()).overlay(alignment: .topTrailing) { Speaker(app: app).padding(.trailing, 18).padding(.top, 8) }.onAppear { shown = true }
    }
    private func go(_ f: @escaping () -> Void) { app.audio.play("menu_click"); app.afterRound(f) }
    private var sep: some View { Rectangle().fill(Pal.soft).frame(height: 1).padding(.horizontal, 16) }
    private func line(_ a: String, _ b: String) -> some View { HStack { Text(a).font(.text(16)); Spacer(); Text(b).font(.head(18)) }.padding(.horizontal, 16).frame(height: 50).accessibilityElement(children: .combine) }
}

// MARK: finds
struct FindsView: View {
    @ObservedObject var app: App
    var body: some View {
        VStack(spacing: 0) {
            Head(app: app, title: L("Находки", "Finds", "Topilmalar"), sub: L("\(app.meta.d.found.count) из \(Quiz.total) собрано в пути", "\(app.meta.d.found.count) of \(Quiz.total) collected on the way", "Yo'lda \(Quiz.total) tadan \(app.meta.d.found.count) tasi topildi"))
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(Topic.allCases) { t in
                        let n = app.meta.found(t), all = Quiz.count(Quiz.levels(t))
                        Button { app.audio.play("menu_click"); app.show(.finds(t)) } label: {
                            HStack(spacing: 14) {
                                Badge(t).frame(width: 60)
                                VStack(alignment: .leading, spacing: 7) { HStack { Text(t.name).font(.text(16, 600)); Spacer(); Text("\(n) / \(all)").font(.text(14)).foregroundColor(Pal.grey) }; Bar(v: Double(n) / Double(max(all, 1)), color: Color(t.color)) }
                            }.padding(.horizontal, 12).padding(.vertical, 8).background(Slab(bg: .white, r: 20, edge: 0.14)).padding(.bottom, 4)
                        }.buttonStyle(Press())
                    }
                }.padding(.horizontal, 20).padding(.vertical, 6)
            }
            AdBanner(app: app)
        }
    }
}
struct Bar: View { let v: Double, color: Color; var back = Pal.soft; var body: some View { GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(back); Capsule().fill(color).frame(width: max(0, g.size.width * v)) } }.frame(height: 6).accessibilityHidden(true) } }

struct ShelfView: View {
    @ObservedObject var app: App
    let topic: Topic
    @State private var open: Item?
    private var texts: Bool { [.truelie, .authors, .movies].contains(topic) }
    var body: some View {
        let items = Quiz.levels(topic).flatMap { $0.items }, n = app.meta.found(topic)
        VStack(spacing: 0) {
            Head(app: app, title: topic.name, sub: L("Находки: \(n) из \(items.count)", "Finds: \(n) of \(items.count)", "Topilmalar: \(items.count) tadan \(n) ta"), back: .finds(nil))
            ScrollView {
                if texts {
                    LazyVStack(spacing: 8) { ForEach(items) { i in if app.meta.d.found.contains(i.id) { Button { open = i } label: { Text(Self.title(i, topic)).font(.text(15, 500)).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading).padding(14).background(RoundedRectangle(cornerRadius: 16).fill(.white)) }.buttonStyle(Press()) } } }.padding(.horizontal, 20)
                    if n == 0 { empty }
                } else {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: 3), spacing: 14) { ForEach(items) { cell($0) } }.padding(.horizontal, 20).padding(.vertical, 6)
                }
            }
        }.sheet(item: $open) { i in FindCard(app: app, topic: topic, item: i) }
    }
    private var empty: some View { VStack(spacing: 12) { Camel().frame(width: 110); Text(L("Здесь появятся вопросы, на которые вы ответили верно.", "Questions you answered correctly will appear here.", "To'g'ri javob bergan savollaringiz shu yerda paydo bo'ladi.")).font(.text(15)).foregroundColor(Pal.grey).multilineTextAlignment(.center) }.padding(40) }
    static func title(_ i: Item, _ t: Topic) -> String { t == .movies ? tr(i.n) : t == .capitals ? "\(tr(i.n)), \(tr(i.c))" : i.q != nil ? tr(i.q) : tr(i.n) }
    @ViewBuilder private func cell(_ i: Item) -> some View {
        if app.meta.d.found.contains(i.id) {
            Button { open = i } label: { VStack(alignment: .leading, spacing: 5) { Group { if let p = i.img { Pic(topic: topic, name: p, fill: true) } }.padding([.flags, .capitals, .weapons].contains(topic) ? 8 : 0).frame(height: 100).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 16)); Text(tr(i.n)).font(.text(13, 500)).lineLimit(2).multilineTextAlignment(.leading) } }.buttonStyle(Press())
        } else {
            VStack(alignment: .leading, spacing: 5) { RoundedRectangle(cornerRadius: 16).strokeBorder(Color(0xB9A3C4), style: StrokeStyle(lineWidth: 2, dash: [6, 5])).overlay(Text("?").font(.head(28)).foregroundColor(Pal.grey)).frame(height: 100); Text(L("Не найдено", "Not found", "Topilmagan")).font(.text(13)).foregroundColor(Pal.grey) }
        }
    }
}
/// a find in full: picture, name, fact, author of the photo
struct FindCard: View {
    @ObservedObject var app: App
    let topic: Topic, item: Item
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 0) {
            HStack { Speaker(app: app, bg: .white, ink: Pal.ink); Spacer(); Round(icon: Ico.no, label: L("Закрыть", "Close", "Yopish")) { dismiss() } }.padding(16)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if let p = item.img { Pic(topic: topic, name: p, whole: true).padding(topic == .flags || topic == .capitals ? 16 : 0).frame(height: 300).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 22)) }
                    Text(ShelfView.title(item, topic)).font(.head(23)).fixedSize(horizontal: false, vertical: true)
                    if topic == .authors, let o = item.o?.first { Text(tr(o)).font(.text(17, 600)).foregroundColor(Pal.ok) }
                    if topic == .truelie { Text(item.v == true ? L("Это правда", "It is true", "Bu rost") : L("Это ложь", "It is false", "Bu yolg'on")).font(.text(17, 600)).foregroundColor(item.v == true ? Pal.ok : Pal.bad) }
                    if let r = item.roles { ForEach(r.indices, id: \.self) { k in Text("\(tr(r[k].r))\n\(tr(r[k].f)), \(String(r[k].y))").font(.text(16)) } }
                    if let f = item.f { Text(tr(f)).font(.text(16)).lineSpacing(3) }
                    if let c = item.cr { Text(L("Изображение: ", "Image: ", "Rasm: ") + c).font(.text(12)).foregroundColor(Pal.grey) }
                }.padding(.horizontal, 20).padding(.bottom, 30).frame(maxWidth: .infinity, alignment: .leading)
            }
        }.foregroundColor(Pal.ink).background(Pal.bg.ignoresSafeArea())
    }
}

// MARK: settings
struct SettingsView: View {
    @ObservedObject var app: App
    var body: some View {
        VStack(spacing: 0) {
            Head(app: app, title: L("Настройки", "Settings", "Sozlamalar"), sub: "Quiz Caravan \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(L("Язык", "Language", "Til")).font(.text(15, 600))
                    HStack(spacing: 8) { ForEach(Lang.all, id: \.0) { l in let on = Lang.code == l.0; Button { app.setLang(l.0) } label: { Text(l.1).font(.text(15, 600)).lineLimit(1).minimumScaleFactor(0.8).foregroundColor(on ? .white : Pal.ink).frame(maxWidth: .infinity, minHeight: 48).background(RoundedRectangle(cornerRadius: 14).fill(on ? Pal.ink : .white)) }.buttonStyle(Press()).accessibilityAddTraits(on ? .isSelected : []) } }.padding(.top, -8)
                    premium
                    Volumes(app: app).padding(16).background(Slab(bg: .white, r: 20, edge: 0.12)).padding(.bottom, 4)
                    VStack(spacing: 0) {
                        row(L("Восстановить покупку", "Restore purchase", "Xaridni tiklash"), app.premium.busy ? "…" : "") { app.premium.restore() }; sep
                        row(L("Авторы изображений и лицензии", "Image authors and licences", "Rasm mualliflari va litsenziyalar"), "\(Quiz.credits.count)") { app.show(.credits) }
                        if AdManager.privacyRequired { sep; row(L("Настройки рекламы", "Ad privacy options", "Reklama sozlamalari"), "") { AdManager.showPrivacy() } }
                    }.background(Slab(bg: .white, r: 20, edge: 0.12)).padding(.bottom, 4)
                    VStack(spacing: 0) {
                        row(L("Политика конфиденциальности", "Privacy Policy", "Maxfiylik siyosati"), "", out: true) { app.open("https://arestilabs.com/privacy") }; sep
                        row(L("Условия использования", "Terms of Use", "Foydalanish shartlari"), "", out: true) { app.open("https://arestilabs.com/terms") }; sep
                        row(L("Другие игры", "Other games", "Boshqa o'yinlar"), "arestilabs.com", out: true) { app.open("https://arestilabs.com") }
                    }.background(Slab(bg: .white, r: 20, edge: 0.12)).padding(.bottom, 4)
                }.padding(.horizontal, 20).padding(.vertical, 8)
            }
        }
    }
    @ViewBuilder private var premium: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Premium").font(.head(19))
                Text(app.premium.active ? L("Включён. Спасибо за поддержку!", "Active. Thank you for your support!", "Yoqilgan. Qo'llab-quvvatlaganingiz uchun rahmat!") : L("Без рекламы, подсказки без ограничений. Один платёж навсегда.", "No ads, unlimited hints. One payment, forever.", "Reklamasiz, cheksiz yordam. Bir marta to'lov, umrbod.")).font(.text(14)).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if !app.premium.active { Button { app.premium.buy() } label: { Text(app.premium.busy ? "…" : app.premium.price ?? L("Купить", "Buy", "Sotib olish")).font(.text(16, 600)).foregroundColor(Pal.ink).lineLimit(1).fixedSize().padding(.horizontal, 18).frame(minHeight: 46).background(Slab(bg: Pal.sun, r: 14)).padding(.bottom, 4) }.buttonStyle(Press()) }
        }.foregroundColor(.white).padding(16).background(Tiles(top: app.premium.active ? Pal.ok : Color(0x7A3FB5), bottom: app.premium.active ? Color(0x064A3A) : Color(0x3A1B6B), seen: 0.1).clipShape(RoundedRectangle(cornerRadius: 22)))
    }
    private var sep: some View { Rectangle().fill(Pal.soft).frame(height: 1).padding(.horizontal, 16) }
    private func row(_ a: String, _ b: String, out: Bool = false, _ tap: @escaping () -> Void) -> some View {
        Button { app.audio.play("menu_click"); tap() } label: { HStack(spacing: 10) { Text(a).font(.text(16)).multilineTextAlignment(.leading); Spacer(minLength: 4); Text(b).font(.text(14)).foregroundColor(Pal.grey); if out { Icon(Ico.out, 16, Pal.grey) } }.padding(.horizontal, 16).padding(.vertical, 8).frame(minHeight: 54).contentShape(Rectangle()) }.buttonStyle(Press())
    }
}

struct CreditsView: View {
    @ObservedObject var app: App
    var body: some View {
        VStack(spacing: 0) {
            Head(app: app, title: L("Авторы и лицензии", "Authors and Licences", "Mualliflar va litsenziyalar"), sub: "", back: .settings)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    Text(L("Изображения взяты с Wikimedia Commons, из собраний музеев и архивов. Размер изменён, некоторые обрезаны. Лицензии Creative Commons: creativecommons.org/licenses. Музыка: leberch, ebunny, miromaxmusic, paulyudin, reganati (Pixabay). Очертания стран: Natural Earth. Флаги: Wikimedia Commons. Шрифты Rubik и Golos Text: SIL Open Font License 1.1. Приложение не связано с актёрами, студиями и правообладателями фильмов.", "The images come from Wikimedia Commons, museum collections and archives. They were resized, some were cropped. Creative Commons licences: creativecommons.org/licenses. Music: leberch, ebunny, miromaxmusic, paulyudin, reganati (Pixabay). Country shapes: Natural Earth. Flags: Wikimedia Commons. Rubik and Golos Text fonts: SIL Open Font License 1.1. The app is not affiliated with the actors, studios or owners of the films.", "Rasmlar Wikimedia Commons, muzey to'plamlari va arxivlardan olingan. O'lchami o'zgartirilgan, ayrimlari qirqilgan. Creative Commons litsenziyalari: creativecommons.org/licenses. Musiqa: leberch, ebunny, miromaxmusic, paulyudin, reganati (Pixabay). Mamlakatlar qiyofasi: Natural Earth. Bayroqlar: Wikimedia Commons. Rubik va Golos Text shriftlari: SIL Open Font License 1.1. Ilova aktyorlar, studiyalar va filmlar egalari bilan bog'liq emas.")).font(.text(14)).foregroundColor(Pal.grey).padding(.bottom, 6)
                    ForEach(Topic.allCases) { t in
                        let l = Quiz.credits.filter { $0.t == t.rawValue }
                        if !l.isEmpty { Text(t.name).font(.head(18)).padding(.top, 10); ForEach(l.indices, id: \.self) { k in item(l[k]) } }
                    }
                }.padding(.horizontal, 20).padding(.bottom, 30)
            }
        }
    }
    @ViewBuilder private func item(_ c: Credit) -> some View {
        let v = VStack(alignment: .leading, spacing: 1) { Text(tr(c.n)).font(.text(14, 500)); Text("\(c.a) · \(c.l)").font(.text(12)).foregroundColor(Pal.grey) }.multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
        if c.u.isEmpty { v } else { Button { app.open(c.u) } label: { HStack { v; Icon(Ico.out, 13, Pal.grey) } } }
    }
}
