import AVFoundation

/// Short sounds and quiet music; both can be switched off in the settings
final class Audio: NSObject, AVAudioPlayerDelegate {
    private(set) var on = UserDefaults.standard.object(forKey: "sound") as? Bool ?? true
    private(set) var music = UserDefaults.standard.object(forKey: "music") as? Bool ?? true
    private var pool = [String: AVAudioPlayer]()
    private let queue = DispatchQueue(label: "sfx", qos: .userInitiated)
    private let tracks: [URL] = ((try? FileManager.default.contentsOfDirectory(at: Files.dir.appendingPathComponent("music"), includingPropertiesForKeys: nil)) ?? []).filter { $0.pathExtension == "m4a" }.shuffled()
    private var song: AVAudioPlayer?, n = 0, active = false, ad = false
    override init() {
        super.init()
        queue.async {
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            for n in ["correct", "wrong", "menu_click", "reward_open", "round_complete", "streak", "game_over"] { if let p = try? AVAudioPlayer(contentsOf: Files.dir.appendingPathComponent("snd/\(n).mp3")) { p.volume = n == "menu_click" ? 0.5 : 0.8; p.prepareToPlay(); self.pool[n] = p } }
        }
    }
    func play(_ n: String) { if on && !Shots.active { queue.async { guard let p = self.pool[n] else { return }; p.currentTime = 0; p.play() } } }
    func toggle() { on.toggle(); UserDefaults.standard.set(on, forKey: "sound"); play("menu_click") }

    // music: silent in the background, during a full-screen ad and when the player listens to something else
    var hasMusic: Bool { !tracks.isEmpty }
    func toggleMusic() { music.toggle(); UserDefaults.standard.set(music, forKey: "music"); update() }
    func awake(_ a: Bool) { active = a; update() }
    func during(ad a: Bool) { ad = a; update() }
    private func update() {
        let want = music && active && !ad && hasMusic && !Shots.active, other = AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint
        queue.async {
            if !want || other { self.song?.pause(); return }
            if self.song == nil { self.load() }
            self.song?.play()
        }
    }
    private func load() { song = try? AVAudioPlayer(contentsOf: tracks[n % tracks.count]); song?.volume = 0.3; song?.delegate = self }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) { queue.async { self.n += 1; self.load() }; DispatchQueue.main.async { self.update() } }
}
