import SwiftUI

struct GameView: View {
    @ObservedObject var app: App
    @ObservedObject var g: Game
    @State private var leave = false
    private var ask: Quiz.Ask { g.ask }
    private var t: Topic { ask.topic }
    private var done: Bool { g.picked != nil }
    private var dark: Bool { t == .sea || t == .truelie }
    private var ink: Color { dark ? .white : Pal.ink }
    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                top
                ScrollViewReader { sv in
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 14) { content(geo.size.height); if done { fact.id("fact") } }.padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 16)
                    }.onChange(of: g.picked) { p in if p != nil { DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { withAnimation { sv.scrollTo("fact", anchor: .bottom) } } } }
                }.id(g.i)
                foot.padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 10)
            }
        }.background((t == .sea ? Color(0x0A2A3D) : t == .truelie ? Color(0x5B3A8C) : Pal.bg).ignoresSafeArea()).preferredColorScheme(dark ? .dark : .light)
        .confirmationDialog(L("Выйти? Этот заход не засчитается.", "Leave? This round will not count.", "Chiqasizmi? Bu urinish hisobga olinmaydi."), isPresented: $leave, titleVisibility: .visible) {
            Button(L("Выйти", "Leave", "Chiqish"), role: .destructive) { if case .level(let t, _) = g.mode { app.show(.city(t)) } else { app.show(.map) } }
            Button(L("Продолжить", "Continue", "Davom etish"), role: .cancel) {}
        }
    }
    private var top: some View {
        HStack(spacing: 12) {
            Round(icon: Ico.back, label: L("Выйти", "Leave", "Chiqish"), bg: t == .sea ? Color(0x17465F) : t == .truelie ? Color(0x6E4DA3) : .white, ink: ink) { if g.i == 0 && !done { if case .level(let t, _) = g.mode { app.show(.city(t)) } else { app.show(.map) } } else { leave = true } }
            VStack(spacing: 7) {
                HStack { Text(g.title).font(.text(14, 600)).lineLimit(1); Spacer(); Text(L("\(g.i + 1) из \(g.asks.count)", "\(g.i + 1) of \(g.asks.count)", "\(g.i + 1) / \(g.asks.count)")).font(.text(14)) }.foregroundColor(ink)
                Bar(v: Double(g.i + (done ? 1 : 0)) / Double(g.asks.count), color: t == .sea ? Color(0x5CC8E8) : t == .truelie ? Color(0xFFB454) : Color(t.color), back: t == .sea ? Color(0x17465F) : t == .truelie ? Color(0x6E4DA3) : Pal.soft)
            }
        }.padding(.horizontal, 20).padding(.top, 8)
    }
    private func q(_ s: String, _ size: CGFloat = 23) -> some View { Text(s).font(.head(size)).foregroundColor(ink).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader) }

    @ViewBuilder private func content(_ h: CGFloat) -> some View {
        // the picture gives its place to the fact after the answer
        let ph = min(max(h * (done ? 0.22 : 0.34), done ? 130 : 180), done ? 190 : 300)
        switch t {
        case .flags:
            q(L("Найдите флаг: \(tr(ask.item.n))", "Find the flag: \(tr(ask.item.n))", "Bayroqni toping: \(tr(ask.item.n))"))
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) { ForEach(ask.options.indices, id: \.self) { flag($0) } }
        case .capitals:
            box(ph, .white) { Pic(topic: t, name: ask.item.img ?? "").padding(12) }
            VStack(alignment: .leading, spacing: 3) { Text(tr(ask.item.c)).font(.head(24)).foregroundColor(Color(t.color)); q(t.question, 19) }
            options
        case .sea:
            box(ph, Color(0x050B12)) { Pic(topic: t, name: ask.item.img ?? "", fill: done).blur(radius: done ? 0 : [16, 9, 4, 0][g.used]).animation(.easeOut(duration: 0.4), value: g.used) }
            if !done {
                HStack(spacing: 8) {
                    Text(L("Воздух", "Air", "Havo")).font(.text(15)).foregroundColor(.white)
                    ForEach(0..<3, id: \.self) { k in Circle().strokeBorder(Color(0x8FE0F5), lineWidth: 2).background(Circle().fill(k < 3 - g.used ? Color(0x8FE0F5) : .clear)).frame(width: 22, height: 22) }
                    Spacer(minLength: 4)
                    if g.used < 3 { Button { g.more() } label: { Text(L("Навести резкость", "Make it sharper", "Aniqroq qilish")).font(.text(15, 600)).foregroundColor(Color(0x0B2430)).lineLimit(1).minimumScaleFactor(0.8).padding(.horizontal, 16).frame(height: 44).background(RoundedRectangle(cornerRadius: 14).fill(Color(0x8FE0F5))) }.buttonStyle(Press()) }
                }.frame(minHeight: 44).accessibilityElement(children: .contain)
            }
            q(t.question); options
        case .truelie:
            VStack(alignment: .leading, spacing: 18) {
                if let p = ask.item.img { Pic(topic: t, name: p).frame(height: done ? ph * 0.85 : ph).clipShape(RoundedRectangle(cornerRadius: 18)); credit }
                Text(tr(ask.item.q)).font(.head(24)).foregroundColor(Pal.ink).fixedSize(horizontal: false, vertical: true)
            }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(RoundedRectangle(cornerRadius: 26).fill(.white))
        case .authors:
            if let p = ask.item.img, done { HStack(spacing: 14) { Pic(topic: t, name: p).frame(width: ph * 0.8, height: ph).clipShape(RoundedRectangle(cornerRadius: 18)); Books().frame(maxWidth: .infinity).frame(height: ph) }; credit } else { Books().frame(maxWidth: .infinity).frame(height: ph * 0.8).padding(.top, 14).background(RoundedRectangle(cornerRadius: 22).fill(Color(t.color))).clipped() }
            q(tr(ask.item.q)); options
        case .movies:
            q(t.question)
            ForEach(0..<3, id: \.self) { role($0) }
            if !done && g.used < 2 { Button { g.more() } label: { Text(L("Открыть ещё одну роль", "Open one more role", "Yana bitta rolni ochish")).font(.text(16, 600)).frame(maxWidth: .infinity, minHeight: 46).background(RoundedRectangle(cornerRadius: 14).strokeBorder(Pal.ink, lineWidth: 2)) }.buttonStyle(Press()) }
            options
        default:
            box(ph, t == .weapons ? .white : Pal.ink) { Pic(topic: t, name: ask.item.img ?? "", fill: done).padding(t == .weapons ? 8 : 0) }
            q(t.question); options
        }
    }
    private func box<V: View>(_ h: CGFloat, _ bg: Color, @ViewBuilder _ v: () -> V) -> some View {
        VStack(alignment: .leading, spacing: 5) { v().frame(maxWidth: .infinity).frame(height: h).background(bg).clipShape(RoundedRectangle(cornerRadius: 22)).accessibilityElement().accessibilityLabel(L("Изображение к вопросу", "Picture for the question", "Savol rasmi")); credit }
    }
    @ViewBuilder private var credit: some View { if let c = ask.item.cr, t != .capitals && t != .flags { Text(c).font(.text(11)).foregroundColor(t == .sea ? Color(0x9CC3D0) : Pal.grey).lineLimit(1) } }

    // answers
    private func look(_ k: Int) -> (Color, Color) {
        if done { return k == ask.right ? (Pal.okBg, Pal.ok) : k == g.picked ? (Pal.badBg, Pal.bad) : (.white, Pal.line) }
        return g.hidden.contains(k) ? (Color(0xDDE9E7), Color(0xDDE9E7)) : (.white, Pal.line)
    }
    private var options: some View {
        VStack(spacing: 9) {
            ForEach(ask.options.indices, id: \.self) { k in
                // after the answer only the right one and the chosen one stay: the fact needs the place
                if !done || k == ask.right || k == g.picked {
                    let c = look(k), off = g.hidden.contains(k) && !done
                    Button { g.answer(k) } label: {
                        HStack { Text(off ? "—" : ask.options[k].text).font(.text(17, 500)).multilineTextAlignment(.leading).foregroundColor(off ? Pal.grey : Pal.ink).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 0); if done { Icon(k == ask.right ? Ico.ok : Ico.no, 20, c.1, 3) } }
                            .padding(.horizontal, 18).padding(.vertical, 8).frame(minHeight: 52).background(RoundedRectangle(cornerRadius: 16).fill(c.0)).overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(c.1, lineWidth: 2))
                    }.buttonStyle(Press()).disabled(done || off)
                }
            }
        }
    }
    private func flag(_ k: Int) -> some View {
        let c = look(k), off = g.hidden.contains(k) && !done
        return Button { g.answer(k) } label: {
            VStack(spacing: 7) {
                Pic(topic: .flags, name: ask.options[k].img ?? "").frame(height: done ? 70 : 92).opacity(off ? 0.12 : 1).shadow(color: .black.opacity(0.25), radius: 1)
                Text(done ? ask.options[k].text : off ? "—" : L("Флаг \(k + 1)", "Flag \(k + 1)", "\(k + 1)-bayroq")).font(.text(14, 600)).foregroundColor(Pal.ink).lineLimit(1).minimumScaleFactor(0.7)
            }.padding(12).background(RoundedRectangle(cornerRadius: 18).fill(c.0)).overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(c.1, lineWidth: 3))
        }.buttonStyle(Press()).disabled(done || off)
    }
    private func role(_ k: Int) -> some View {
        let on = done || k <= g.used, r = ask.item.roles?[k]
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(on ? tr(r?.r) : L("Роль закрыта", "Hidden role", "Yopiq rol")).font(.head(17))
                Text(on ? "\(tr(r?.f)), \(String(r?.y ?? 0))" : L("За ответ останется меньше очков", "Opening it lowers the prize", "Ochilsa, ochko kamayadi")).font(.text(14)).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0); Text("+\(6 - 2 * k)").font(.text(14, 600))
        }.foregroundColor(on ? .white : Color(0x34505C)).padding(.horizontal, 16).padding(.vertical, 9).frame(minHeight: 58).background(RoundedRectangle(cornerRadius: 14).fill(on ? Pal.ink : Pal.soft)).accessibilityElement(children: .combine)
    }
    private var verdict: String {
        let p = g.last > 0 ? "+\(g.last)" : g.last < 0 ? "−\(-g.last)" : "0"
        if t == .truelie { let v = ask.item.v == true; return (g.good ? (v ? L("Верно, это правда!", "Right, it is true!", "To'g'ri, bu rost!") : L("Верно, это ложь!", "Right, it is false!", "To'g'ri, bu yolg'on!")) : (v ? L("Нет, это правда.", "No, it is true.", "Yo'q, bu rost.") : L("Нет, это ложь.", "No, it is false.", "Yo'q, bu yolg'on."))) + " " + p }
        return (g.good ? L("Верно!", "Right!", "To'g'ri!") : L("Мимо.", "Missed.", "Xato.")) + " " + p
    }
    private var fact: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(verdict).font(.head(17)).foregroundColor(g.good ? Color(0x7FE3C0) : Color(0xFFB4A6))
            if let f = ask.item.f { Text((t == .weapons ? L("Где и когда: ", "Where and when: ", "Qayerda va qachon: ") : "") + tr(f)).font(.text(15)).lineSpacing(2).fixedSize(horizontal: false, vertical: true) }
        }.foregroundColor(.white).padding(.horizontal, 16).padding(.vertical, 13).frame(maxWidth: .infinity, alignment: .leading).background(RoundedRectangle(cornerRadius: 18).fill(t == .sea ? Color(0x17465F) : Pal.ink))
    }

    @ViewBuilder private var foot: some View {
        if done { Big(g.i + 1 < g.asks.count ? L("Далее", "Next", "Keyingisi") : L("Итоги", "Results", "Natijalar"), t == .truelie ? .white : Pal.red, t == .truelie ? Color(0x4A2B7A) : .white) { g.next() } }
        else if t == .truelie {
            HStack(spacing: 12) { tf(L("Ложь", "False", "Yolg'on"), Color(0xFFB454), Color(0x2B1600), 0); tf(L("Правда", "True", "Rost"), Color(0x8FE0F5), Color(0x0B2430), 1) }
        } else if g.canHint {
            let n = app.meta.d.hints
            if app.premium.active || n > 0 {
                Big(L("Убрать два ответа", "Remove two answers", "Ikki javobni olib tashlash") + (app.premium.active ? "" : " · \(n)"), dark ? Color(0x17465F) : Pal.soft, ink) { g.hint(); app.changed() }
            } else if AdManager.canReward {
                Big(L("Видео: +3 подсказки", "Watch a video: +3 hints", "Video: +3 yordam"), dark ? Color(0x17465F) : Pal.soft, ink) { AdManager.showRewarded { app.meta.edit { $0.hints += 3 }; app.audio.play("reward_open"); app.changed() } }
            } else { Text(L("Новые подсказки дают за три звезды и задание дня", "Three stars and the task of the day bring new hints", "Uch yulduz va kun topshirig'i yangi yordam beradi")).font(.text(13)).foregroundColor(dark ? Color(0x9CC3D0) : Pal.grey).multilineTextAlignment(.center).frame(maxWidth: .infinity, minHeight: 40) }
        }
    }
    private func tf(_ s: String, _ bg: Color, _ ink: Color, _ k: Int) -> some View { Button { g.answer(k) } label: { Text(s).font(.head(21, bold: true)).foregroundColor(ink).frame(maxWidth: .infinity, minHeight: 68).background(RoundedRectangle(cornerRadius: 22).fill(bg)) }.buttonStyle(Press()) }
}
/// a shelf with one mysterious book
struct Books: View {
    private let b: [(CGFloat, CGFloat, CGFloat, UInt32)] = [(0, 40, 40, 0x8A3B12), (44, 24, 34, 0x14598C), (82, 52, 28, 0xD9A441), (196, 34, 32, 0xA12C5C), (232, 56, 38, 0x0B7A70), (274, 28, 30, 0x47525C), (118, 6, 70, 0xC8372D)]
    var body: some View {
        GeometryReader { g in
            let k = min(g.size.width / 340, g.size.height / 200)
            ZStack(alignment: .topLeading) {
                ForEach(b.indices, id: \.self) { i in RoundedRectangle(cornerRadius: 5 * k).fill(Color(b[i].3)).frame(width: b[i].2 * k, height: (200 - b[i].1) * k).offset(x: b[i].0 * k, y: b[i].1 * k) }
                Text("?").font(.head(46 * k)).foregroundColor(Color(0xFFD98A)).frame(width: 70 * k).offset(x: 118 * k, y: 68 * k)
                Path { p in p.addRect(CGRect(x: 126 * k, y: 24 * k, width: 54 * k, height: 3 * k)); p.addRect(CGRect(x: 126 * k, y: 178 * k, width: 54 * k, height: 3 * k)) }.fill(Color(0xFFD98A))
            }.frame(width: 304 * k, height: 200 * k).frame(width: g.size.width, height: g.size.height, alignment: .bottom)
        }.accessibilityHidden(true)
    }
}
