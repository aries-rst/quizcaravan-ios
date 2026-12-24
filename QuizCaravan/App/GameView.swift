import SwiftUI

struct GameView: View {
    @ObservedObject var app: App
    @ObservedObject var g: Game
    @State private var leave = false
    private var ask: Quiz.Ask { g.ask }
    private var t: Topic { ask.topic }
    private var done: Bool { g.picked != nil }
    var body: some View {
        VStack(spacing: 0) {
                top
                GeometryReader { s in
                    ScrollViewReader { sv in
                        ScrollView(showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 14) { content(s.size); if done { fact.id("fact") } }.padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 12).frame(minHeight: s.size.height, alignment: .top)
                        }.onChange(of: g.picked) { p in if p != nil { DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { withAnimation { sv.scrollTo("fact", anchor: .bottom) } } } }
                    }.id(g.i)
                }
                foot.padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 8)
        }.background(t.tiles.ignoresSafeArea())
        .alert(L("Выйти?", "Leave?", "Chiqasizmi?"), isPresented: $leave) {
            Button(L("Выйти", "Leave", "Chiqish"), role: .destructive) { if case .level(let t, _) = g.mode { app.show(.city(t)) } else { app.show(.map) } }
            Button(L("Продолжить", "Continue", "Davom etish"), role: .cancel) {}
        } message: { Text(L("Этот заход не засчитается.", "This round will not count.", "Bu urinish hisobga olinmaydi.")) }
    }
    private var top: some View {
        HStack(spacing: 12) {
            Round(icon: Ico.back, label: L("Выйти", "Leave", "Chiqish"), bg: .white.opacity(0.2), ink: .white) { if g.i == 0 && !done { if case .level(let t, _) = g.mode { app.show(.city(t)) } else { app.show(.map) } } else { leave = true } }
            VStack(spacing: 7) {
                HStack { Text(g.title).font(.text(14, 600)).lineLimit(1); Spacer(); Text(L("\(g.i + 1) из \(g.asks.count)", "\(g.i + 1) of \(g.asks.count)", "\(g.i + 1) / \(g.asks.count)")).font(.text(14)) }.foregroundColor(.white)
                Bar(v: Double(g.i + (done ? 1 : 0)) / Double(g.asks.count), color: Pal.sun, back: .white.opacity(0.25))
            }
            Speaker(app: app)
        }.padding(.horizontal, 20).padding(.top, 8)
    }
    private func q(_ s: String, _ size: CGFloat = 24) -> some View { Text(s).font(.head(size, bold: true)).foregroundColor(.white).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader) }

    /// the picture takes the place that the answers leave, but keeps its proportions; after the answer it gives the place to the fact
    private func picH(_ s: CGSize, _ left: CGFloat) -> CGFloat {
        let most = min(max(done ? s.height * 0.42 : s.height - left - 4 * tall(s) + (s.height < 570 ? 105 : 0), 150), done ? 250 : 430)
        guard let a = ask.item.ar, a > 0 else { return most }
        return min(most, max((s.width - 48) / a, 140))
    }
    @ViewBuilder private func content(_ s: CGSize) -> some View {
        switch t {
        case .flags:
            Spacer(minLength: 0)
            VStack(spacing: 2) { Text(L("Найдите флаг", "Find the flag", "Bayroqni toping")).font(.text(17, 500)); q(tr(ask.item.n), 30).multilineTextAlignment(.center) }.foregroundColor(.white).frame(maxWidth: .infinity).accessibilityElement(children: .combine)
            let fh = min(max((s.height - 210) / 2 - 62, 80), 130)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible())], spacing: 16) { ForEach(ask.options.indices, id: \.self) { flag($0, done ? min(fh, 84) : fh) } }.padding(.top, 8)
            Spacer(minLength: 0)
        case .capitals:
            let ph = picH(s, 415)
            box(ph) { Pic(topic: t, name: ask.item.img ?? "").padding(14) }
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 2) { Text(tr(ask.item.c)).font(.head(28, bold: true)).foregroundColor(Pal.sun); q(t.question, 19) }
            options(s)
        case .sea:
            let ph = picH(s, 435)
            box(ph) { Pic(topic: t, name: ask.item.img ?? "", fill: true).background(Color(0x050B12)).blur(radius: done ? 0 : [16, 9, 4, 0][g.used]).animation(.easeOut(duration: 0.4), value: g.used) }
            if !done {
                HStack(spacing: 8) {
                    Text(L("Воздух", "Air", "Havo")).font(.text(15, 500)).foregroundColor(.white)
                    ForEach(0..<3, id: \.self) { k in Circle().strokeBorder(Color(0x8FE0F5), lineWidth: 2).background(Circle().fill(k < 3 - g.used ? Color(0x8FE0F5) : .clear)).frame(width: 22, height: 22) }
                    Spacer(minLength: 4)
                    if g.used < 3 { Button { g.more() } label: { Text(L("Навести резкость", "Make it sharper", "Aniqroq qilish")).font(.text(15, 600)).foregroundColor(Color(0x0B2430)).lineLimit(1).minimumScaleFactor(0.8).padding(.horizontal, 16).frame(height: 44).background(Slab(bg: Color(0x8FE0F5), r: 14)).padding(.bottom, 4) }.buttonStyle(Press()) }
                }.frame(minHeight: 48).accessibilityElement(children: .contain)
            }
            Spacer(minLength: 0)
            q(t.question); options(s)
        case .truelie:
            let ph = picH(s, 250)
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 14) {
                if let p = ask.item.img { Pic(topic: t, name: p).frame(height: min(ph, 330)).clipShape(RoundedRectangle(cornerRadius: 18)); if let c = ask.item.cr { Text(c).font(.text(11)).foregroundColor(Pal.grey).lineLimit(1).padding(.top, -8) } }
                Text(tr(ask.item.q)).font(.head(25, bold: true)).foregroundColor(Pal.ink).fixedSize(horizontal: false, vertical: true)
            }.padding(14).frame(maxWidth: .infinity, alignment: .leading).background(Slab(bg: Pal.cream, r: 28))
            Spacer(minLength: 0)
        case .authors:
            let ph = min(max(s.height - 420, 150), done ? 190 : 240)
            if let p = ask.item.img, done { HStack(spacing: 14) { Pic(topic: t, name: p).frame(width: ph * 0.8, height: ph).clipShape(RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Pal.cream, lineWidth: 5)); Books().frame(maxWidth: .infinity).frame(height: ph) }; credit } else { Books().frame(maxWidth: .infinity).frame(height: ph).padding(.top, 14).background(RoundedRectangle(cornerRadius: 24).fill(.black.opacity(0.22))).overlay(alignment: .bottom) { Rectangle().fill(Color(0xD9A441)).frame(height: 7) }.clipShape(RoundedRectangle(cornerRadius: 24)) }
            Spacer(minLength: 0)
            q(tr(ask.item.q)); options(s)
        case .movies:
            q(t.question)
            ForEach(0..<3, id: \.self) { role($0) }
            if !done && g.used < 2 { Button { g.more() } label: { Text(L("Открыть ещё одну роль", "Open one more role", "Yana bitta rolni ochish")).font(.text(16, 600)).foregroundColor(.white).frame(maxWidth: .infinity, minHeight: 46).background(RoundedRectangle(cornerRadius: 16).strokeBorder(.white.opacity(0.7), lineWidth: 2)) }.buttonStyle(Press()) }
            Spacer(minLength: 0)
            options(s)
        default:
            let ph = picH(s, 405)
            box(ph) { Pic(topic: t, name: ask.item.img ?? "", whole: t == .dino || t == .weapons) }
            Spacer(minLength: 0)
            q(t.question); options(s)
        }
    }
    /// a picture in a cream frame
    private func box<V: View>(_ h: CGFloat, @ViewBuilder _ v: () -> V) -> some View {
        VStack(alignment: .leading, spacing: 9) { v().frame(maxWidth: .infinity).frame(height: h).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 20)).padding(6).background(Slab(bg: Pal.cream, r: 26)).accessibilityElement().accessibilityLabel(L("Изображение к вопросу", "Picture for the question", "Savol rasmi")); credit }
    }
    @ViewBuilder private var credit: some View { if let c = ask.item.cr, t != .capitals && t != .flags { Text(c).font(.text(11)).foregroundColor(.white.opacity(0.75)).lineLimit(1) } }

    // answers
    private func look(_ k: Int) -> (Color, Color) {
        if done { return k == ask.right ? (Pal.okBg, Pal.ok) : k == g.picked ? (Pal.badBg, Pal.bad) : (.white, Pal.line) }
        return g.hidden.contains(k) ? (Color(t.color), Color(t.color)) : (.white, .white)
    }
    /// bigger buttons on tall phones
    private func tall(_ s: CGSize) -> CGFloat { s.height > 640 ? 10 : 0 }
    private func options(_ s: CGSize) -> some View {
        Group {
            if !done && s.height < 570 {
                // a small phone: two answers in a row, so that all four are seen at once
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 9, alignment: .top), GridItem(.flexible(), alignment: .top)], spacing: 8) { ForEach(ask.options.indices, id: \.self) { option($0, 60, small: true) } }
            } else {
                // after the answer only the right one and the chosen one stay: the fact needs the place
                VStack(spacing: 9) { ForEach(ask.options.indices.filter { !done || $0 == ask.right || $0 == g.picked }, id: \.self) { option($0, 52 + tall(s)) } }
            }
        }
    }
    private func option(_ k: Int, _ h: CGFloat, small: Bool = false) -> some View {
        let c = look(k), off = g.hidden.contains(k) && !done
        return Button { g.answer(k) } label: {
            HStack(spacing: 12) {
                if !done && !small { Text(["A", "B", "C", "D"][k % 4]).font(.head(15, bold: true)).foregroundColor(.white).frame(width: 30, height: 30).background(Circle().fill(Color(off ? t.deep : t.color))).accessibilityHidden(true) }
                Text(off ? "—" : ask.options[k].text).font(.text(small ? 15 : 17, 600)).multilineTextAlignment(.leading).lineLimit(small ? 3 : nil).minimumScaleFactor(small ? 0.75 : 1).foregroundColor(off ? .white : Pal.ink).fixedSize(horizontal: false, vertical: !small)
                Spacer(minLength: 0); if done { Icon(k == ask.right ? Ico.ok : Ico.no, 20, c.1, 3) }
            }.padding(.horizontal, 12).padding(.vertical, small ? 4 : 8).frame(minHeight: h, maxHeight: small ? h : nil).background(Slab(bg: c.0, r: 18, edge: off ? 0 : 0.25)).overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(c.1, lineWidth: 2)).padding(.bottom, 4)
        }.buttonStyle(Press()).disabled(done || off)
    }
    private func flag(_ k: Int, _ h: CGFloat) -> some View {
        let c = look(k), off = g.hidden.contains(k) && !done
        return Button { g.answer(k) } label: {
            VStack(spacing: 7) {
                Pic(topic: .flags, name: ask.options[k].img ?? "").frame(height: h).opacity(off ? 0.12 : 1).shadow(color: .black.opacity(0.35), radius: 1.5)
                Text(done ? ask.options[k].text : off ? "—" : L("Флаг \(k + 1)", "Flag \(k + 1)", "\(k + 1)-bayroq")).font(.text(14, 600)).foregroundColor(off ? .white : Pal.ink).lineLimit(1).minimumScaleFactor(0.7)
            }.padding(12).background(Slab(bg: c.0, r: 22, edge: off ? 0 : 0.25)).overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(c.1, lineWidth: 3)).padding(.bottom, 4)
        }.buttonStyle(Press()).disabled(done || off)
    }
    private func role(_ k: Int) -> some View {
        let on = done || k <= g.used, r = ask.item.roles?[k]
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(on ? tr(r?.r) : L("Роль закрыта", "Hidden role", "Yopiq rol")).font(.head(17))
                Text(on ? "\(tr(r?.f)), \(String(r?.y ?? 0))" : L("За ответ останется меньше очков", "Opening it lowers the prize", "Ochilsa, ochko kamayadi")).font(.text(14)).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0); Text("+\(6 - 2 * k)").font(.head(15, bold: true)).foregroundColor(on ? Pal.ink : .white).padding(.horizontal, 10).padding(.vertical, 5).background(Capsule().fill(on ? Pal.sun : .white.opacity(0.18)))
        }.foregroundColor(on ? Pal.ink : .white).padding(.horizontal, 14).padding(.vertical, 9).frame(minHeight: 58).background(Group { if on { Slab(bg: Pal.cream, r: 18) } else { RoundedRectangle(cornerRadius: 18).fill(.white.opacity(0.14)) } }).padding(.bottom, on ? 4 : 0).accessibilityElement(children: .combine)
    }
    private var verdict: String {
        let p = g.last > 0 ? "+\(g.last)" : g.last < 0 ? "−\(-g.last)" : "0"
        if t == .truelie { let v = ask.item.v == true; return (g.good ? (v ? L("Верно, это правда!", "Right, it is true!", "To'g'ri, bu rost!") : L("Верно, это ложь!", "Right, it is false!", "To'g'ri, bu yolg'on!")) : (v ? L("Нет, это правда.", "No, it is true.", "Yo'q, bu rost.") : L("Нет, это ложь.", "No, it is false.", "Yo'q, bu yolg'on."))) + " " + p }
        return (g.good ? L("Верно!", "Right!", "To'g'ri!") : L("Мимо.", "Missed.", "Xato.")) + " " + p
    }
    private var fact: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(verdict).font(.head(19, bold: true)).foregroundColor(g.good ? Pal.ok : Pal.bad)
            if let f = ask.item.f { Text((t == .weapons ? L("Где и когда: ", "Where and when: ", "Qayerda va qachon: ") : "") + tr(f)).font(.text(16)).lineSpacing(2).fixedSize(horizontal: false, vertical: true) }
        }.foregroundColor(Pal.ink).padding(.horizontal, 16).padding(.vertical, 13).frame(maxWidth: .infinity, alignment: .leading).background(Slab(bg: Pal.cream, r: 20)).padding(.bottom, 4)
    }

    @ViewBuilder private var foot: some View {
        if done { Big(g.i + 1 < g.asks.count ? L("Далее", "Next", "Keyingisi") : L("Итоги", "Results", "Natijalar"), Pal.sun, Pal.ink) { g.next() } }
        else if t == .truelie {
            HStack(spacing: 12) { tf(L("Ложь", "False", "Yolg'on"), Color(0xFFB454), Color(0x2B1600), 0); tf(L("Правда", "True", "Rost"), Color(0x8FE0F5), Color(0x0B2430), 1) }
        } else if g.canHint {
            let n = app.meta.d.hints
            if app.premium.active || n > 0 {
                Big(L("Убрать два ответа", "Remove two answers", "Ikki javobni olib tashlash") + (app.premium.active ? "" : " · \(n)"), Color(t.color), .white) { g.hint(); app.changed() }
            } else if AdManager.canReward {
                Big(L("Видео: +3 подсказки", "Watch a video: +3 hints", "Video: +3 yordam"), Color(t.color), .white) { AdManager.showRewarded { app.meta.edit { $0.hints += 3 }; app.audio.play("reward_open"); app.changed() } }
            } else { Text(L("Новые подсказки дают за три звезды и задание дня", "Three stars and the task of the day bring new hints", "Uch yulduz va kun topshirig'i yangi yordam beradi")).font(.text(13)).foregroundColor(.white.opacity(0.85)).multilineTextAlignment(.center).frame(maxWidth: .infinity, minHeight: 40) }
        }
    }
    private func tf(_ s: String, _ bg: Color, _ ink: Color, _ k: Int) -> some View { Button { g.answer(k) } label: { Text(s).font(.head(21, bold: true)).foregroundColor(ink).frame(maxWidth: .infinity, minHeight: 68).background(Slab(bg: bg, r: 24)).padding(.bottom, 4) }.buttonStyle(Press()) }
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
