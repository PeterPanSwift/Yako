import SwiftUI
import Foundation
import AVFoundation

@MainActor
final class GameAudio {
    static let shared = GameAudio()
    enum Cue: String, CaseIterable {
        case parade = "Parade", bell = "Bell", dice = "Dice", hop = "Hop"
        case flame = "Flame", victory = "Victory"

        var gain: Float {
            switch self {
            case .parade: return 0.26
            case .bell: return 0.65
            case .dice: return 0.57
            case .hop: return 0.37
            case .flame: return 0.41
            case .victory: return 0.53
            }
        }
    }

    private var players: [Cue: AVAudioPlayer] = [:]
    private var active = true
    private var celebrating = false
    private(set) var music = true
    private(set) var effects = true

    private init() {
        #if os(iOS)
        music = !UserDefaults.standard.bool(forKey: "musicOff")
        effects = !UserDefaults.standard.bool(forKey: "effectsOff")
        // Follow the silent switch and allow other apps to keep playing.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for cue in Cue.allCases {
            do {
                guard let url = Bundle.main.url(forResource: cue.rawValue, withExtension: "wav") else {
                    assertionFailure("Missing \(cue.rawValue)")
                    continue
                }
                let player = try AVAudioPlayer(contentsOf: url)
                player.volume = cue.gain
                if cue == .parade { player.numberOfLoops = -1 }
                player.prepareToPlay()
                players[cue] = player
            } catch {
                print("Audio unavailable for \(cue.rawValue): \(error)")
            }
        }
        #endif
    }

    func setMusic(_ enabled: Bool) {
        music = enabled
        #if os(iOS)
        UserDefaults.standard.set(!music, forKey: "musicOff")
        #endif
        syncLoop()
    }

    func setEffects(_ enabled: Bool) {
        effects = enabled
        #if os(iOS)
        UserDefaults.standard.set(!effects, forKey: "effectsOff")
        #endif
        if enabled { play(.bell) } else { silenceEffects() }
    }

    private func silenceEffects() {
        for (key, player) in players where key != .parade { player.pause() }
    }

    func setActive(_ enabled: Bool) {
        active = enabled
        if !active { silenceEffects() }
        syncLoop()
    }

    func syncLoop() {
        guard let loop = players[.parade] else { return }
        if music && active && !celebrating {
            if !loop.isPlaying { loop.play() }
        } else {
            loop.pause()
        }
    }

    func play(_ cue: Cue) {
        if cue == .victory && effects { celebrating = true }
        syncLoop()
        guard active, effects, cue != .parade, let player = players[cue] else { return }
        player.currentTime = 0
        player.play()
    }

    func reset() {
        celebrating = false
        silenceEffects()
        syncLoop()
    }
}

#if os(iOS)
@MainActor
struct SoundControls: View {
    @State private var music = GameAudio.shared.music
    @State private var effects = GameAudio.shared.effects

    var body: some View {
        HStack(spacing: 12) {
            Button {
                music.toggle()
                GameAudio.shared.setMusic(music)
            } label: { setting("音樂", music) }
            Button {
                effects.toggle()
                GameAudio.shared.setEffects(effects)
            } label: { setting("音效", effects) }
        }
    }

    func setting(_ name: String, _ enabled: Bool) -> some View {
        Text(name + (enabled ? "　開" : "　關"))
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(enabled ? navy : ivory)
            .frame(width: 112, height: 44)
            .background(enabled ? gold : navy)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(gold, lineWidth: 1))
    }
}
#endif
