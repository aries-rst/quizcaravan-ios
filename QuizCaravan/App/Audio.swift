import AVFoundation

/// Short sounds and quiet music; each has its own volume, zero is silence
final class Audio: NSObject, AVAudioPlayerDelegate {
    /// 0...1, what the sliders show
    private(set) var sound = UserDefaults.standard.object(forKey: "vol_sound") as? Double ?? 0.6
    private(set) var music = UserDefaults.standard.object(forKey: "vol_music") as? Double ?? 0.2
    private var pool = [String: AVAudioPlayer]()
    private let queue = DispatchQueue(label: "sfx", qos: .userInitiated)
    private let tracks: [URL] = ((try? FileManager.default.contentsOfDirectory(at: Files.dir.appendingPathComponent("music"), includingPropertiesForKeys: nil)) ?? []).filter { $0.pathExtension == "m4a" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
    private var song: AVAudioPlayer?, n = 0, active = false, ad = false
    override init() {
        super.init()
        queue.async {
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            for n in ["correct", "wrong", "menu_click", "reward_open", "round_complete", "streak", "game_over"] { if let p = try? AVAudioPlayer(contentsOf: Files.dir.appendingPathComponent("snd/\(n).mp3")) { p.prepareToPlay(); self.pool[n] = p } }
        }
    }
    func play(_ n: String) {
        if sound <= 0.01 || Shots.active { return }
        let v = Float(sound) * (n == "menu_click" ? 0.6 : 1)
        queue.async { guard let p = self.pool[n] else { return }; p.volume = v; p.currentTime = 0; p.play() }
    }
    func setSound(_ v: Double) { sound = v; UserDefaults.standard.set(v, forKey: "vol_sound") }

    // music: silent in the background, during a full-screen ad and when the player listens to something else
    var hasMusic: Bool { !tracks.isEmpty }
    func setMusic(_ v: Double) {
        let was = music > 0.01; music = v; UserDefaults.standard.set(v, forKey: "vol_music")
        let k = loud; queue.async { self.song?.volume = k }
        if was != (v > 0.01) { update() }
    }
    private var loud: Float { Float(music) * 0.8 }
    func awake(_ a: Bool) { active = a; update() }
    func during(ad a: Bool) { ad = a; update() }
    private func update() {
        let k = loud, want = music > 0.01 && active && !ad && hasMusic && !Shots.active, other = AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint
        queue.async {
            if !want || other { self.song?.pause(); return }
            if self.song == nil { self.load() }
            self.song?.volume = k; self.song?.play()
        }
    }
    private func load() { song = try? AVAudioPlayer(contentsOf: tracks[n % tracks.count]); song?.delegate = self }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) { queue.async { self.n += 1; self.load() }; DispatchQueue.main.async { self.update() } }
}
