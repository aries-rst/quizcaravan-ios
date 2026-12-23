import AVFoundation

/// Short sounds; can be switched off in the settings
final class Audio {
    private(set) var on = UserDefaults.standard.object(forKey: "sound") as? Bool ?? true
    private var pool = [String: AVAudioPlayer]()
    private let queue = DispatchQueue(label: "sfx", qos: .userInitiated)
    init() {
        queue.async {
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            for n in ["correct", "wrong", "menu_click", "reward_open", "round_complete", "streak", "game_over"] { if let p = try? AVAudioPlayer(contentsOf: Files.dir.appendingPathComponent("snd/\(n).mp3")) { p.volume = n == "menu_click" ? 0.5 : 0.8; p.prepareToPlay(); self.pool[n] = p } }
        }
    }
    func play(_ n: String) { if on && !Shots.active { queue.async { guard let p = self.pool[n] else { return }; p.currentTime = 0; p.play() } } }
    func toggle() { on.toggle(); UserDefaults.standard.set(on, forKey: "sound"); play("menu_click") }
}
