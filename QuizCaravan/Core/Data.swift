import Foundation

struct Role: Decodable { let y: Int, f: [String], r: [String] }
/// One question or one object of a topic. All texts come as [Russian, English, Uzbek].
struct Item: Decodable, Identifiable {
    let id: String
    let n, f, c, q: [String]?
    let o: [[String]]?
    let v: Bool?
    let img: String?, ar: Double?, g: String?, cr: String?
    let roles: [Role]?
}
struct Level: Decodable { let t: [String], items: [Item] }
struct Credit: Decodable { let t: String, n: [String], a: String, l: String, u: String }

enum Topic: String, CaseIterable, Identifiable {
    case flags, capitals, truelie, sea, animals, dino, dogs, cats, authors, weapons, movies
    var id: String { rawValue }
    var name: String {
        switch self {
        case .flags: return L("Флаги мира", "World Flags", "Dunyo bayroqlari")
        case .capitals: return L("Столицы", "Capitals", "Poytaxtlar")
        case .truelie: return L("Правда или ложь", "True or False", "Rost yoki yolg'on")
        case .sea: return L("Морские обитатели", "Sea Creatures", "Dengiz jonivorlari")
        case .animals: return L("Редкие животные", "Rare Animals", "Noyob hayvonlar")
        case .dino: return L("Динозавры", "Dinosaurs", "Dinozavrlar")
        case .dogs: return L("Породы собак", "Dog Breeds", "It zotlari")
        case .cats: return L("Породы кошек", "Cat Breeds", "Mushuk zotlari")
        case .authors: return L("Книги и авторы", "Books and Authors", "Kitoblar va mualliflar")
        case .weapons: return L("Старинное оружие", "Historic Arms", "Qadimiy qurollar")
        case .movies: return L("Звёзды кино", "Movie Stars", "Kino yulduzlari")
        }
    }
    /// what the player does in this city
    var how: String {
        switch self {
        case .flags: return L("Найдите нужный флаг среди четырёх", "Find the right flag among four", "To'rtta bayroq ichidan keraklisini toping")
        case .capitals: return L("Назовите столицу по очертаниям страны", "Name the capital by the shape of the country", "Mamlakat qiyofasiga qarab poytaxtini ayting")
        case .truelie: return L("Решите, правда это или миф", "Decide whether it is a fact or a myth", "Bu haqiqatmi yoki afsonami, toping")
        case .sea: return L("Узнайте, кто в глубине. Чем меньше воздуха потрачено, тем больше очков", "Find out who is in the deep. The less air you use, the more points you get", "Chuqurlikda kim borligini toping. Havo qancha kam sarflansa, ochko shuncha ko'p")
        case .movies: return L("Угадайте актёра по его ролям", "Guess the actor by the roles", "Aktyorni rollariga qarab toping")
        case .authors: return L("Вспомните, кто написал книгу", "Remember who wrote the book", "Kitobni kim yozganini eslang")
        case .animals: return L("Узнайте животное по фотографии", "Recognise the animal in the photo", "Hayvonni suratidan taniing")
        case .dino: return L("Узнайте динозавра по рисунку", "Recognise the dinosaur in the picture", "Dinozavrni rasmidan taniing")
        case .dogs, .cats: return L("Узнайте породу по фотографии", "Recognise the breed in the photo", "Zotni suratidan taniing")
        case .weapons: return L("Узнайте музейный экспонат", "Recognise the museum piece", "Muzey ashyosini taniing")
        }
    }
    var color: UInt32 {
        switch self {
        case .flags: return 0xC2352B; case .capitals: return 0x0B7A70; case .truelie: return 0x6A3FC0; case .sea: return 0x14629F
        case .animals: return 0x2F7A2A; case .dino: return 0x96600F; case .dogs: return 0xB04E18; case .cats: return 0xB82E68
        case .authors: return 0x7F5230; case .weapons: return 0x4A5D80; case .movies: return 0x3A42B0
        }
    }
    /// the lower, darker end of the city's gradient
    var deep: UInt32 {
        switch self {
        case .flags: return 0x6B1626; case .capitals: return 0x063C48; case .truelie: return 0x2C1466; case .sea: return 0x071F45
        case .animals: return 0x123D22; case .dino: return 0x4A2A10; case .dogs: return 0x5C2016; case .cats: return 0x5E1545
        case .authors: return 0x3D2119; case .weapons: return 0x1D2740; case .movies: return 0x161A55
        }
    }
    var icon: String {
        switch self {
        case .flags: return "M6 21V4M6 4c4-2 7 2 12 0v9c-5 2-8-2-12 0"
        case .capitals: return "M4 21h16M6 21V10M10 21V10M14 21V10M18 21V10M3 10h18L12 4z"
        case .truelie: return "M4 9l3 3 5-6M14 14l6 6M20 14l-6 6"
        case .sea: return "M3 12c4-6 11-6 15 0-4 6-11 6-15 0zM18 12l4-4v8zM8 11h.01"
        case .animals: return "M12 20c-4 0-6-2-6-4 0-3 3-5 6-5s6 2 6 5c0 2-2 4-6 4zM6 9h.01M10 5h.01M14 5h.01M18 9h.01"
        case .dino: return "M4 20c0-8 4-10 8-10V6c0-2 6-3 8 0l-4 2v4c0 5-3 8-8 8zM9 20v-3"
        case .dogs: return "M5 6l3 2h8l3-2v7c0 4-3 7-7 7s-7-3-7-7zM9 13h.01M15 13h.01M11 16h2"
        case .cats: return "M5 4l4 4h6l4-4v9c0 4-3 7-7 7s-7-3-7-7zM9 13h.01M15 13h.01"
        case .authors: return "M4 5c3-1 6-1 8 1 2-2 5-2 8-1v14c-3-1-6-1-8 1-2-2-5-2-8-1zM12 6v14"
        case .weapons: return "M19 5l-9 9M19 5v4l-8 8-3-3 7-9zM6 14l4 4M7 17l-3 3"
        case .movies: return "M4 10h16v10H4zM4 10l1-5 15-1v6M9 5l-2 5M14 4l-2 6"
        }
    }
    var question: String {
        switch self {
        case .dino: return L("Что это за динозавр?", "Which dinosaur is this?", "Bu qaysi dinozavr?")
        case .dogs, .cats: return L("Какая это порода?", "Which breed is this?", "Bu qaysi zot?")
        case .weapons: return L("Что это за оружие?", "What is this weapon called?", "Bu qurol nima deb ataladi?")
        case .movies: return L("Кто сыграл все эти роли?", "Who played all these roles?", "Bu rollarning hammasini kim o'ynagan?")
        case .capitals: return L("Какая столица у этой страны?", "What is the capital of this country?", "Bu mamlakatning poytaxti qaysi?")
        default: return L("Кто это?", "Who is this?", "Bu kim?")
        }
    }
}

enum Files {
    static let dir: URL = Bundle.main.resourceURL!.appendingPathComponent("Res")
    static func data(_ name: String) -> Data { (try? Data(contentsOf: dir.appendingPathComponent(name))) ?? Data() }
}

enum Quiz {
    static let topics: [String: [Level]] = (try? JSONDecoder().decode([String: [Level]].self, from: Files.data("data.json"))) ?? [:]
    static let credits: [Credit] = (try? JSONDecoder().decode([Credit].self, from: Files.data("credits.json"))) ?? []
    static let total = topics.values.reduce(0) { $0 + count($1) }
    static func levels(_ t: Topic) -> [Level] { topics[t.rawValue] ?? [] }
    static func count(_ l: [Level]) -> Int { l.reduce(0) { $0 + $1.items.count } }

    struct Option { let text: String, img: String?, right: Bool }
    struct Ask: Identifiable {
        let topic: Topic, item: Item, options: [Option]
        var id: String { item.id }
        var right: Int { options.firstIndex { $0.right } ?? 0 }
    }
    /// Four answers in a random order, the wrong ones come from the same level
    static func ask(_ t: Topic, _ l: Int, _ item: Item, _ rnd: inout Rnd) -> Ask {
        var o = [Option]()
        let same = levels(t)[l].items.filter { $0.id != item.id }
        switch t {
        case .truelie: break
        case .animals, .authors: o = (item.o ?? []).enumerated().map { Option(text: tr($1), img: nil, right: $0 == 0) }
        case .movies:
            let near = same.filter { $0.g == item.g }.shuffled(using: &rnd), far = levels(t).flatMap { $0.items }.filter { x in x.g == item.g && x.id != item.id && !near.contains { $0.id == x.id } }.shuffled(using: &rnd)
            o = [Option(text: tr(item.n), img: nil, right: true)] + (near + far).prefix(3).map { Option(text: tr($0.n), img: nil, right: false) }
        default: o = [Option(text: tr(item.n), img: item.img, right: true)] + same.shuffled(using: &rnd).prefix(3).map { Option(text: tr($0.n), img: $0.img, right: false) }
        }
        return Ask(topic: t, item: item, options: o.shuffled(using: &rnd))
    }
    static func level(_ t: Topic, _ l: Int) -> [Ask] {
        var r = Rnd(UInt64.random(in: 1 ... .max)); return levels(t)[l].items.shuffled(using: &r).map { ask(t, l, $0, &r) }
    }
    /// Ten questions from ten different cities. With a seed (the date) everybody gets the same ones.
    static func mix(_ seed: UInt64) -> [Ask] {
        var r = Rnd(seed)
        return Topic.allCases.shuffled(using: &r).prefix(10).map { t in let ls = levels(t), l = Int(r.next() % UInt64(ls.count)); return ask(t, l, ls[l].items.randomElement(using: &r)!, &r) }
    }
}
/// SplitMix64
struct Rnd: RandomNumberGenerator {
    private var s: UInt64
    init(_ seed: UInt64) { s = seed }
    mutating func next() -> UInt64 { s &+= 0x9E3779B97F4A7C15; var z = s; z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9; z = (z ^ (z >> 27)) &* 0x94D049BB133111EB; return z ^ (z >> 31) }
}

/// Everything the player has reached: points, stars, finds, hints
struct Save: Codable {
    var points = 0, hints = 5, rounds = 0
    var found = Set<String>()
    /// "flags:3" -> 1...3 stars
    var stars = [String: Int]()
    var daily = "", streak = 0
}
final class Meta {
    private(set) var d: Save
    init() { d = UserDefaults.standard.data(forKey: "save").flatMap { try? JSONDecoder().decode(Save.self, from: $0) } ?? Save() }
    func edit(_ f: (inout Save) -> Void) { f(&d); if !Shots.active { UserDefaults.standard.set(try? JSONEncoder().encode(d), forKey: "save") } }
    func stars(_ t: Topic, _ l: Int) -> Int { d.stars["\(t.rawValue):\(l)"] ?? 0 }
    func stars(_ t: Topic) -> Int { Quiz.levels(t).indices.reduce(0) { $0 + stars(t, $1) } }
    var allStars: Int { d.stars.values.reduce(0, +) }
    /// all cities are open; the levels of a city open one after another
    func isOpen(_ t: Topic, _ l: Int) -> Bool { l == 0 || stars(t, l - 1) > 0 }
    func found(_ t: Topic) -> Int { d.found.filter { $0.hasPrefix(t.rawValue + ":") }.count }
    var rank: String {
        switch d.points {
        case ..<200: return L("Погонщик", "Camel Driver", "Tuyakash")
        case ..<800: return L("Путник", "Traveller", "Yo'lovchi")
        case ..<2000: return L("Проводник", "Guide", "Yo'lboshchi")
        case ..<4000: return L("Караван-баши", "Caravan Leader", "Karvonboshi")
        default: return L("Мудрец пути", "Sage of the Road", "Yo'l donishmandi")
        }
    }
    static func day(_ add: Int = 0) -> String {
        let c = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: Calendar.current.date(byAdding: .day, value: add, to: Date()) ?? Date())
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
    var dailyDone: Bool { d.daily == Meta.day() }
}

// MARK: languages
enum Lang {
    static let all = [("uz", "O'zbekcha"), ("ru", "Русский"), ("en", "English")]
    static var code = "en" { didSet { i = code == "ru" ? 0 : code == "uz" ? 2 : 1 } }
    private(set) static var i = 1
}
func L(_ ru: String, _ en: String, _ uz: String) -> String { Lang.i == 0 ? ru : Lang.i == 1 ? en : uz }
func tr(_ a: [String]?) -> String { guard let a = a, a.count > Lang.i else { return "" }; return a[Lang.i] }
/// "5 stars" in three languages
func plural(_ n: Int, _ one: String, _ few: String, _ many: String) -> String {
    let a = n % 10, b = n % 100; return a == 1 && b != 11 ? one : a >= 2 && a <= 4 && (b < 12 || b > 14) ? few : many
}
