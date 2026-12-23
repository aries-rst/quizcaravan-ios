import Foundation
import StoreKit

/// One-time purchase (non-consumable in App Store Connect, id below):
/// removes all ads and makes the hints unlimited.
final class Premium {
    static let PRODUCT = "com.ariesrst.quizcaravan.app.premium"
    private unowned let app: App
    private(set) var active: Bool
    private(set) var price: String?
    private var product: Product?
    /// a purchase or a restore is running: Apple's sheet opens a few seconds after the tap, and every extra tap would queue one more sheet
    private(set) var busy = false
    init(_ app: App) { self.app = app; active = UserDefaults.standard.bool(forKey: "premium"); AdManager.premium = active }

    func start() {
        Task { @MainActor in
            await load(); await refresh(false)
            for await r in Transaction.updates { if case .verified(let x) = r, x.productID == Premium.PRODUCT { apply(x.revocationDate == nil); await x.finish() } }
        }
    }
    @MainActor private func load() async { if let p = try? await Product.products(for: [Premium.PRODUCT]).first { product = p; price = p.displayPrice; app.changed() } }
    @MainActor private func refresh(_ manual: Bool) async {
        var own = false
        for await r in Transaction.currentEntitlements { if case .verified(let x) = r, x.productID == Premium.PRODUCT, x.revocationDate == nil { own = true } }
        apply(own)
        if manual { app.toast(own ? L("Premium включён", "Premium is active", "Premium yoqildi") : L("Покупка не найдена", "No purchase was found", "Xarid topilmadi")) }
    }
    /// "Restore purchase"
    func restore() {
        if busy { return }
        busy = true; app.changed()
        Task { @MainActor in try? await AppStore.sync(); await refresh(true); busy = false; app.changed() }
    }
    func buy() {
        if busy || active { return }
        busy = true; app.changed()
        Task { @MainActor in
            defer { busy = false; app.changed() }
            if product == nil { await load() }
            guard let p = product else { app.toast(L("Магазин сейчас недоступен. Попробуйте позже", "The store is not available now. Try again later", "Do'kon hozir ishlamayapti. Keyinroq urinib ko'ring")); return }
            do {
                switch try await p.purchase() {
                case .success(.verified(let x)): apply(true); await x.finish(); app.audio.play("reward_open"); app.toast(L("Спасибо! Premium включён", "Thank you! Premium is active", "Rahmat! Premium yoqildi"))
                case .pending: app.toast(L("Покупка ждёт подтверждения", "The purchase is waiting for approval", "Xarid tasdiqlanishini kutmoqda"))
                default: break
                }
            } catch { app.toast(L("Магазин сейчас недоступен. Попробуйте позже", "The store is not available now. Try again later", "Do'kon hozir ishlamayapti. Keyinroq urinib ko'ring")) }
        }
    }
    private func apply(_ v: Bool) {
        if active == v { return }
        active = v; AdManager.premium = v; UserDefaults.standard.set(v, forKey: "premium"); app.changed()
    }
}
