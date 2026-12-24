import SwiftUI

// MARK: the map with the cities
struct MapView: View {
    @ObservedObject var app: App
    private let step: CGFloat = 122, topPad: CGFloat = 60
    private func at(_ i: Int, _ w: CGFloat) -> CGPoint { CGPoint(x: i % 2 == 0 ? w * 0.27 : w * 0.73, y: topPad + CGFloat(i) * step) }
    var body: some View {
        VStack(spacing: 0) {
            header
            GeometryReader { g in
                let w = g.size.width, all = Topic.allCases, h = topPad + CGFloat(all.count) * step + 40
                ScrollView(showsIndicators: false) {
                    ZStack(alignment: .topLeading) {
                        dunes(w, h)
                        road(w, all.count).stroke(Pal.cream, style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [2, 13]))
                        Camel().frame(width: 74).position(x: w / 2 + 6, y: at(0, w).y + step / 2 - 4)
                        ForEach(Array(all.enumerated()), id: \.1) { i, t in stop(t).frame(width: 170).position(x: at(i, w).x, y: at(i, w).y) }
                    }.frame(width: w, height: h)
                }
            }.ignoresSafeArea(edges: .bottom)
        }.onAppear { AdManager.start(app) }
    }
    private var header: some View {
        let m = app.meta
        return VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) { Text(L("Караван знаний", "Quiz Caravan", "Bilim karvoni")).font(.head(25, bold: true)).accessibilityAddTraits(.isHeader); Text(m.rank).font(.text(14)).foregroundColor(Pal.headInk) }
                Spacer(); Round(icon: Ico.tune, label: L("Настройки", "Settings", "Sozlamalar"), bg: Pal.head2, ink: .white) { app.audio.play("menu_click"); app.show(.settings) }
            }
            HStack(spacing: 10) {
                stat("\(m.d.points)", plural(m.d.points, L("очко", "point", "ochko"), L("очка", "points", "ochko"), L("очков", "points", "ochko")))
                stat("\(m.allStars)", plural(m.allStars, L("звезда", "star", "yulduz"), L("звезды", "stars", "yulduz"), L("звёзд", "stars", "yulduz")))
                Button { app.audio.play("menu_click"); app.show(.finds(nil)) } label: { stat("\(m.d.found.count)", plural(m.d.found.count, L("находка", "find", "topilma"), L("находки", "finds", "topilma"), L("находок", "finds", "topilma")), link: true) }.buttonStyle(Press())
            }
            HStack(spacing: 10) {
                task(L("Задание дня", "Task of the Day", "Kun topshirig'i"), m.dailyDone ? L("Пройдено. Дней подряд: \(m.d.streak)", "Done. Days in a row: \(m.d.streak)", "Bajarildi. Ketma-ket kun: \(m.d.streak)") : L("10 вопросов, +20 очков", "10 questions, +20 points", "10 savol, +20 ochko"), Pal.teal, Color(0x0B2430)) { app.play(.daily) }
                task(L("Смешанный путь", "Mixed Trip", "Aralash yo'l"), L("Вопросы из разных городов", "Questions from different cities", "Turli shaharlardan savollar"), Color(0xF2C27B), Color(0x3A2208)) { app.play(.mixed) }
            }
        }.foregroundColor(.white).padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 18).background(RoundedCorner(28).fill(Pal.ink).ignoresSafeArea(edges: .top))
    }
    private func stat(_ n: String, _ s: String, link: Bool = false) -> some View {
        HStack { VStack(alignment: .leading, spacing: 1) { Text(n).font(.head(19)); Text(s).font(.text(13)).foregroundColor(Pal.headInk) }.lineLimit(1).minimumScaleFactor(0.7); Spacer(minLength: 0); if link { Icon(Ico.next, 16, Pal.headInk) } }
            .padding(.horizontal, 12).padding(.vertical, 9).background(RoundedRectangle(cornerRadius: 14).fill(Pal.head2)).accessibilityElement(children: .combine)
    }
    private func task(_ t: String, _ s: String, _ bg: Color, _ ink: Color, _ tap: @escaping () -> Void) -> some View {
        Button(action: tap) { VStack(alignment: .leading, spacing: 2) { Text(t).font(.head(16)).lineLimit(1).minimumScaleFactor(0.7); Text(s).font(.text(13)).lineLimit(2).multilineTextAlignment(.leading).minimumScaleFactor(0.85); Spacer(minLength: 0) }.foregroundColor(ink).frame(maxWidth: .infinity, alignment: .leading).frame(height: 58).padding(.horizontal, 14).padding(.vertical, 10).background(RoundedRectangle(cornerRadius: 18).fill(bg)) }.buttonStyle(Press())
    }
    private func stop(_ t: Topic) -> some View {
        let got = app.meta.stars(t), of = Quiz.levels(t).count * 3
        return Button { app.audio.play("menu_click"); app.show(.city(t)) } label: {
            VStack(spacing: 4) {
                Icon(t.icon, 32, .white, 1.9).frame(width: 66, height: 66).background(Circle().fill(Color(t.color))).overlay(Circle().stroke(Pal.cream, lineWidth: 4))
                VStack(spacing: 1) { Text(t.name).font(.head(15)).foregroundColor(Pal.ink); HStack(spacing: 3) { Svg(Ico.star).fill(Pal.gold).frame(width: 11, height: 11); Text("\(got) / \(of)").font(.text(12)).foregroundColor(Pal.grey) } }.lineLimit(1).padding(.horizontal, 10).padding(.vertical, 4).background(RoundedRectangle(cornerRadius: 10).fill(Pal.cream))
            }
        }.buttonStyle(Press()).accessibilityLabel(t.name).accessibilityValue("\(got) / \(of)")
    }
    private func road(_ w: CGFloat, _ n: Int) -> Path {
        Path { p in p.move(to: at(0, w)); for i in 1..<n { let a = at(i - 1, w), b = at(i, w); p.addCurve(to: b, control1: CGPoint(x: a.x, y: a.y + step * 0.75), control2: CGPoint(x: b.x, y: b.y - step * 0.75)) } }
    }
    private func dunes(_ w: CGFloat, _ h: CGFloat) -> some View {
        let c: [UInt32] = [0xF2C27B, 0xEDB565, 0xE5A652, 0xDB9544, 0xCC8238, 0xB96E2E]
        return ZStack(alignment: .topLeading) {
            Color(c[0])
            ForEach(1..<c.count, id: \.self) { i in
                let y = h * CGFloat(i) / CGFloat(c.count) - 40
                Path { p in p.move(to: CGPoint(x: 0, y: y)); p.addCurve(to: CGPoint(x: w * 0.62, y: y - 14), control1: CGPoint(x: w * 0.2, y: y - 54), control2: CGPoint(x: w * 0.42, y: y + 34)); p.addCurve(to: CGPoint(x: w, y: y - 8), control1: CGPoint(x: w * 0.78, y: y - 44), control2: CGPoint(x: w * 0.92, y: y - 24)); p.addLine(to: CGPoint(x: w, y: h + 200)); p.addLine(to: CGPoint(x: 0, y: h + 200)); p.closeSubpath() }.fill(Color(c[i]))
            }
        }.frame(width: w, height: h)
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
            Head(app: app, title: topic.name, sub: topic.how)
            ScrollView {
                LazyVStack(spacing: 10) { ForEach(Quiz.levels(topic).indices, id: \.self) { row($0) } }.padding(.horizontal, 20).padding(.vertical, 6)
            }
            AdBanner(app: app)
        }
    }
    private func row(_ l: Int) -> some View {
        let lv = Quiz.levels(topic)[l], open = app.meta.isOpen(topic, l), s = app.meta.stars(topic, l)
        return Button { if open { app.play(.level(topic, l)) } else { app.toast(L("Сначала получите звезду на уровне \(l)", "First earn a star on level \(l)", "Avval \(l)-bosqichda yulduz oling")) } } label: {
            HStack(spacing: 14) {
                ZStack { RoundedRectangle(cornerRadius: 14).fill(open ? Color(topic.color) : Pal.soft); if open { Text("\(l + 1)").font(.head(19)).foregroundColor(.white) } else { Icon(Ico.lock, 22, Pal.grey) } }.frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 2) { Text(tr(lv.t)).font(.text(16, 600)).multilineTextAlignment(.leading).foregroundColor(open ? Pal.ink : Pal.grey); Text(L("Вопросов: \(lv.items.count)", "Questions: \(lv.items.count)", "Savollar: \(lv.items.count)")).font(.text(13)).foregroundColor(Pal.grey) }
                Spacer(minLength: 4); if open { Stars(n: s, size: 17) }
            }.padding(12).background(RoundedRectangle(cornerRadius: 20).fill(open ? Color.white : Color(0xDDE9E7)))
        }.buttonStyle(Press())
    }
}

// MARK: the end of a round
struct ResultView: View {
    @ObservedObject var app: App
    let g: Game
    private var level: (Topic, Int)? { if case .level(let t, let l) = g.mode { return (t, l) }; return nil }
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    Camel().frame(width: 130).padding(.top, 34)
                    Text(g.stars == 3 ? L("Блестяще!", "Brilliant!", "Ajoyib!") : g.stars > 0 ? L("Караван идёт дальше", "The caravan moves on", "Karvon yo'lda davom etadi") : L("Нужен ещё один заход", "One more try is needed", "Yana bir urinish kerak")).font(.head(26, bold: true)).multilineTextAlignment(.center)
                    Text(g.title).font(.text(16)).foregroundColor(Pal.grey)
                    Stars(n: g.stars, size: 44)
                    VStack(spacing: 0) {
                        line(L("Верных ответов", "Right answers", "To'g'ri javoblar"), "\(g.right) / \(g.asks.count)"); sep
                        line(L("Очки", "Points", "Ochkolar"), (g.gained >= 0 ? "+" : "−") + "\(abs(g.gained))"); sep
                        line(L("Новые находки", "New finds", "Yangi topilmalar"), "\(g.fresh)")
                        if g.bonus > 0 { sep; line(L("Подсказка в подарок", "A free hint", "Sovg'a yordam"), "+1") }
                    }.background(RoundedRectangle(cornerRadius: 20).fill(.white))
                    if g.stars == 0 && level != nil { Text(L("Звезда даётся за 40% верных ответов, три звезды за 90%.", "One star takes 40% of right answers, three stars take 90%.", "Bir yulduz uchun 40%, uch yulduz uchun 90% to'g'ri javob kerak.")).font(.text(14)).foregroundColor(Pal.grey).multilineTextAlignment(.center) }
                }.padding(.horizontal, 24)
            }
            VStack(spacing: 10) {
                if let (t, l) = level, g.stars > 0, l + 1 < Quiz.levels(t).count { Big(L("Следующий уровень", "Next level", "Keyingi bosqich")) { go { app.play(.level(t, l + 1)) } } }
                HStack(spacing: 10) {
                    if g.mode != .daily { Big(g.mode == .mixed ? L("Ещё раз", "Again", "Yana") : L("Повторить", "Repeat", "Takrorlash"), Pal.soft, Pal.ink) { go { app.play(g.mode) } } }
                    Big(L("К карте", "To the map", "Xaritaga"), Pal.ink) { go { if let (t, _) = level { app.show(.city(t)) } else { app.show(.map) } } }
                }
                Button { app.share(L("Мой результат в «Караване знаний»: \(g.title), \(g.right) из \(g.asks.count)", "My result in Quiz Caravan: \(g.title), \(g.right) of \(g.asks.count)", "«Bilim karvoni»dagi natijam: \(g.title), \(g.asks.count) tadan \(g.right) ta")) } label: { Text(L("Поделиться результатом", "Share the result", "Natijani ulashish")).font(.text(16, 600)).frame(maxWidth: .infinity, minHeight: 44) }
            }.padding(.horizontal, 20).padding(.top, 8)
            AdBanner(app: app)
        }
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
                                Icon(t.icon, 26, .white, 1.9).frame(width: 48, height: 48).background(RoundedRectangle(cornerRadius: 14).fill(Color(t.color)))
                                VStack(alignment: .leading, spacing: 7) { HStack { Text(t.name).font(.text(16, 600)); Spacer(); Text("\(n) / \(all)").font(.text(14)).foregroundColor(Pal.grey) }; Bar(v: Double(n) / Double(max(all, 1)), color: Color(t.color)) }
                            }.padding(12).background(RoundedRectangle(cornerRadius: 20).fill(.white))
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
        }.sheet(item: $open) { i in FindCard(topic: topic, item: i) }
    }
    private var empty: some View { VStack(spacing: 12) { Camel().frame(width: 110); Text(L("Здесь появятся вопросы, на которые вы ответили верно.", "Questions you answered correctly will appear here.", "To'g'ri javob bergan savollaringiz shu yerda paydo bo'ladi.")).font(.text(15)).foregroundColor(Pal.grey).multilineTextAlignment(.center) }.padding(40) }
    static func title(_ i: Item, _ t: Topic) -> String { t == .movies ? tr(i.n) : t == .capitals ? "\(tr(i.n)), \(tr(i.c))" : i.q != nil ? tr(i.q) : tr(i.n) }
    @ViewBuilder private func cell(_ i: Item) -> some View {
        if app.meta.d.found.contains(i.id) {
            Button { open = i } label: { VStack(alignment: .leading, spacing: 5) { Group { if let p = i.img { Pic(topic: topic, name: p, fill: true) } }.padding([.flags, .capitals, .weapons].contains(topic) ? 8 : 0).frame(height: 100).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 16)); Text(tr(i.n)).font(.text(13, 500)).lineLimit(2).multilineTextAlignment(.leading) } }.buttonStyle(Press())
        } else {
            VStack(alignment: .leading, spacing: 5) { RoundedRectangle(cornerRadius: 16).strokeBorder(Color(0x8FA9AC), style: StrokeStyle(lineWidth: 2, dash: [6, 5])).overlay(Text("?").font(.head(28)).foregroundColor(Color(0x4F6A72))).frame(height: 100); Text(L("Не найдено", "Not found", "Topilmagan")).font(.text(13)).foregroundColor(Color(0x4F6A72)) }
        }
    }
}
/// a find in full: picture, name, fact, author of the photo
struct FindCard: View {
    let topic: Topic, item: Item
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(spacing: 0) {
            HStack { Spacer(); Round(icon: Ico.no, label: L("Закрыть", "Close", "Yopish")) { dismiss() } }.padding(16)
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
                    VStack(spacing: 0) {
                        row(L("Звуки", "Sounds", "Tovushlar"), app.audio.on ? L("включены", "on", "yoqilgan") : L("выключены", "off", "o'chirilgan")) { app.audio.toggle(); app.changed() }; sep
                        row(L("Восстановить покупку", "Restore purchase", "Xaridni tiklash"), app.premium.busy ? "…" : "") { app.premium.restore() }; sep
                        row(L("Авторы изображений и лицензии", "Image authors and licences", "Rasm mualliflari va litsenziyalar"), "\(Quiz.credits.count)") { app.show(.credits) }
                        if AdManager.privacyRequired { sep; row(L("Настройки рекламы", "Ad privacy options", "Reklama sozlamalari"), "") { AdManager.showPrivacy() } }
                    }.background(RoundedRectangle(cornerRadius: 20).fill(.white))
                    VStack(spacing: 0) {
                        row(L("Политика конфиденциальности", "Privacy Policy", "Maxfiylik siyosati"), "", out: true) { app.open("https://arestilabs.com/privacy") }; sep
                        row(L("Условия использования", "Terms of Use", "Foydalanish shartlari"), "", out: true) { app.open("https://arestilabs.com/terms") }; sep
                        row(L("Другие игры", "Other games", "Boshqa o'yinlar"), "arestilabs.com", out: true) { app.open("https://arestilabs.com") }
                    }.background(RoundedRectangle(cornerRadius: 20).fill(.white))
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
            if !app.premium.active { Button { app.premium.buy() } label: { Text(app.premium.busy ? "…" : app.premium.price ?? L("Купить", "Buy", "Sotib olish")).font(.text(16, 600)).foregroundColor(Color(0x8E1F17)).lineLimit(1).fixedSize().padding(.horizontal, 16).frame(minHeight: 46).background(RoundedRectangle(cornerRadius: 14).fill(.white)) }.buttonStyle(Press()) }
        }.foregroundColor(.white).padding(16).background(RoundedRectangle(cornerRadius: 20).fill(app.premium.active ? Pal.ok : Pal.red))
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
                    Text(L("Изображения взяты с Wikimedia Commons, из собраний музеев и архивов. Размер изменён, некоторые обрезаны. Лицензии Creative Commons: creativecommons.org/licenses. Очертания стран: Natural Earth. Флаги: Wikimedia Commons. Шрифты Rubik и Golos Text: SIL Open Font License 1.1. Приложение не связано с актёрами, студиями и правообладателями фильмов.", "The images come from Wikimedia Commons, museum collections and archives. They were resized, some were cropped. Creative Commons licences: creativecommons.org/licenses. Country shapes: Natural Earth. Flags: Wikimedia Commons. Rubik and Golos Text fonts: SIL Open Font License 1.1. The app is not affiliated with the actors, studios or owners of the films.", "Rasmlar Wikimedia Commons, muzey to'plamlari va arxivlardan olingan. O'lchami o'zgartirilgan, ayrimlari qirqilgan. Creative Commons litsenziyalari: creativecommons.org/licenses. Mamlakatlar qiyofasi: Natural Earth. Bayroqlar: Wikimedia Commons. Rubik va Golos Text shriftlari: SIL Open Font License 1.1. Ilova aktyorlar, studiyalar va filmlar egalari bilan bog'liq emas.")).font(.text(14)).foregroundColor(Pal.grey).padding(.bottom, 6)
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
