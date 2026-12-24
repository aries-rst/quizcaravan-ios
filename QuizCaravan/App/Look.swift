import SwiftUI

extension Color { init(_ h: UInt32) { self.init(red: Double(h >> 16 & 255) / 255, green: Double(h >> 8 & 255) / 255, blue: Double(h & 255) / 255) } }
enum Pal {
    static let ink = Color(0x0F2A38), bg = Color(0xEAF3F2), red = Color(0xC8372D), teal = Color(0x2BB3A3), soft = Color(0xD2E2E0), grey = Color(0x3E5561), line = Color(0xC4D8D5)
    static let ok = Color(0x0B7A56), okBg = Color(0xBFE8D6), bad = Color(0xB3261E), badBg = Color(0xF9D3CB), cream = Color(0xFFF6E6), head2 = Color(0x1D4354), headInk = Color(0xB9D3D6), gold = Color(0xE0A21B)
}
extension Font {
    static func head(_ s: CGFloat, bold: Bool = false) -> Font { .custom(bold ? "Rubik-Bold" : "Rubik-SemiBold", fixedSize: s) }
    static func text(_ s: CGFloat, _ w: Int = 400) -> Font { .custom(w >= 600 ? "GolosText-SemiBold" : w >= 500 ? "GolosText-Medium" : "GolosText-Regular", fixedSize: s) }
}

/// A small reader of SVG paths (M L H V C S Z, absolute and relative) for the icons and the map
struct Svg: Shape {
    let d: String, w: CGFloat, h: CGFloat
    init(_ d: String, _ w: CGFloat = 24, _ h: CGFloat = 24) { self.d = d; self.w = w; self.h = h }
    func path(in r: CGRect) -> Path { Svg.read(d).applying(CGAffineTransform(translationX: r.minX, y: r.minY).scaledBy(x: r.width / w, y: r.height / h)) }
    private static var cache = [String: Path]()
    static func read(_ d: String) -> Path {
        if let p = cache[d] { return p }
        var tok = [String](), num = ""
        func flush() { if !num.isEmpty { tok.append(num); num = "" } }
        for c in d {
            if c.isLetter { flush(); tok.append(String(c)) } else if c == " " || c == "," { flush() }
            else if c == "-" { flush(); num = "-" } else if c == "." && num.contains(".") { flush(); num = "." } else { num.append(c) }
        }
        flush()
        var p = Path(), i = 0, cmd = "M", cur = CGPoint.zero, start = CGPoint.zero, ctl = CGPoint.zero
        func n() -> CGFloat { defer { i += 1 }; return i < tok.count ? CGFloat(Double(tok[i]) ?? 0) : 0 }
        while i < tok.count {
            if let c = tok[i].first, c.isLetter { cmd = tok[i]; i += 1 }
            let rel = cmd == cmd.lowercased(), o = rel ? cur : .zero
            func pt() -> CGPoint { let x = n(), y = n(); return CGPoint(x: o.x + x, y: o.y + y) }
            switch cmd.uppercased() {
            case "M": cur = pt(); start = cur; ctl = cur; p.move(to: cur); cmd = rel ? "l" : "L"
            case "L": cur = pt(); ctl = cur; p.addLine(to: cur)
            case "H": cur.x = o.x + n(); ctl = cur; p.addLine(to: cur)
            case "V": cur.y = o.y + n(); ctl = cur; p.addLine(to: cur)
            case "C": let a = pt(), b = pt(), e = pt(); p.addCurve(to: e, control1: a, control2: b); ctl = b; cur = e
            case "S": let a = CGPoint(x: 2 * cur.x - ctl.x, y: 2 * cur.y - ctl.y), b = pt(), e = pt(); p.addCurve(to: e, control1: a, control2: b); ctl = b; cur = e
            case "Z": p.closeSubpath(); cur = start; ctl = cur
            default: i += 1
            }
        }
        cache[d] = p; return p
    }
}
struct Icon: View {
    let d: String, size: CGFloat, color: Color, line: CGFloat
    init(_ d: String, _ size: CGFloat, _ color: Color = Pal.ink, _ line: CGFloat = 2) { self.d = d; self.size = size; self.color = color; self.line = line }
    var body: some View { Svg(d).stroke(color, style: StrokeStyle(lineWidth: line * size / 24, lineCap: .round, lineJoin: .round)).frame(width: size, height: size).accessibilityHidden(true) }
}
enum Ico {
    static let back = "M19 12H5M11 6l-6 6 6 6", next = "M5 12h14M13 6l6 6-6 6", tune = "M4 7h9M19 7h1M4 17h1M11 17h9M16 4c4 0 4 6 0 6s-4-6 0-6M8 14c4 0 4 6 0 6s-4-6 0-6", lock = "M6 11h12v9H6zM9 11V8c0-4 6-4 6 0v3"
    static let star = "M12 3l2.7 5.8 6.3.7-4.700 4.300 1.300 6.200L12 16.900 6.400 20l1.300-6.200L3 9.500l6.300-.7z", ok = "M5 13l4 4L19 7", no = "M6 6l12 12M18 6L6 18", out = "M9 6h9v9M18 6L6 18"
}
/// one to three stars
struct Stars: View {
    let n: Int; var size: CGFloat = 16; var off = Color(0xC4D8D5)
    var body: some View { HStack(spacing: size / 6) { ForEach(0..<3, id: \.self) { i in Svg(Ico.star).fill(i < n ? Pal.gold : off).frame(width: size, height: size) } }.accessibilityElement().accessibilityLabel("\(n) / 3") }
}

enum Pics {
    private static let cache: NSCache<NSString, UIImage> = { let c = NSCache<NSString, UIImage>(); c.countLimit = 60; return c }()
    static func get(_ t: String, _ name: String) -> UIImage? {
        let k = "\(t)/\(name)"; if let i = cache.object(forKey: k as NSString) { return i }
        guard let i = UIImage(contentsOfFile: Files.dir.appendingPathComponent("pics/\(k).webp").path) else { return nil }
        let r = i.preparingForDisplay() ?? i; cache.setObject(r, forKey: k as NSString); return r
    }
}
/// A picture that fills its box when the proportions allow it, otherwise is shown whole
struct Pic: View {
    let topic: Topic, name: String
    /// whole: show it all; fill: always fill the box (small cells, the shrunk picture after the answer)
    var whole = false, fill = false
    var body: some View {
        GeometryReader { g in
            if let i = Pics.get(topic.rawValue, name) {
                let a = i.size.width / i.size.height, b = g.size.width / max(g.size.height, 1), fit = whole || topic == .flags || topic == .capitals || topic == .weapons || (!fill && (a / b < 0.62 || a / b > 1.9))
                Image(uiImage: i).resizable().renderingMode(topic == .capitals ? .template : .original).interpolation(.medium).aspectRatio(contentMode: fit ? .fit : .fill)
                    .foregroundColor(Color(Topic.capitals.color)).frame(width: g.size.width, height: g.size.height, alignment: fit ? .center : .init(horizontal: .center, vertical: a < 1 ? .top : .center)).clipped()
            }
        }
    }
}

struct Press: ButtonStyle { func makeBody(configuration c: Configuration) -> some View { c.label.opacity(c.isPressed ? 0.75 : 1).scaleEffect(c.isPressed ? 0.98 : 1) } }
struct Big: View {
    let text: String; var bg = Pal.red; var ink = Color.white; let tap: () -> Void
    init(_ text: String, _ bg: Color = Pal.red, _ ink: Color = .white, _ tap: @escaping () -> Void) { self.text = text; self.bg = bg; self.ink = ink; self.tap = tap }
    var body: some View { Button(action: tap) { Text(text).font(.head(18)).foregroundColor(ink).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 12).frame(maxWidth: .infinity, minHeight: 54).background(RoundedRectangle(cornerRadius: 18).fill(bg)).contentShape(Rectangle()) }.buttonStyle(Press()) }
}
struct Round: View {
    let icon: String, label: String; var bg = Color.white; var ink = Pal.ink; let tap: () -> Void
    var body: some View { Button(action: tap) { Icon(icon, 22, ink, 2.4).frame(width: 44, height: 44).background(Circle().fill(bg)) }.buttonStyle(Press()).accessibilityLabel(label) }
}
/// header of the inner screens: the way back, title, one line under it
struct Head: View {
    @ObservedObject var app: App
    let title: String, sub: String; var back: Page = .map
    var body: some View {
        HStack(spacing: 12) {
            Round(icon: Ico.back, label: L("Назад", "Back", "Orqaga")) { app.audio.play("menu_click"); app.show(back) }
            VStack(alignment: .leading, spacing: 1) { Text(title).font(.head(23, bold: true)).lineLimit(2).minimumScaleFactor(0.7).accessibilityAddTraits(.isHeader); if !sub.isEmpty { Text(sub).font(.text(14)).foregroundColor(Pal.grey) } }
            Spacer(minLength: 0)
        }.foregroundColor(Pal.ink).padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 10)
    }
}
