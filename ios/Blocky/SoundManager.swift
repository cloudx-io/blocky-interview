//
//  SoundManager.swift
//  JimsGame
//
//  Manages all audio: sound effects and background music
//

import AVFoundation
import SpriteKit
import AudioToolbox

class SoundManager {
    static let shared = SoundManager()

    // MARK: - Properties

    private let midiPlayer = MIDIPlayer()
    private var backgroundMusicTimer: Timer?

    // System sound IDs for effects
    private let soundEffects: [String: SystemSoundID] = [
        "pickup": 1104,    // Key press click
        "place": 1105,     // Lock sound
        "clear": 1025,     // SMS received (plays twice for emphasis)
        "gameover": 1006   // Calendar alert
    ]

    // MARK: - Initialization

    private init() {
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            // Use .playback category to ensure audio plays even in silent mode
            // mixWithOthers allows it to play alongside other apps
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .default,
                options: [.mixWithOthers]
            )
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ Audio session configured for playback")
        } catch {
            print("❌ Failed to set up audio session: \(error)")
        }
    }

    // MARK: - Background Music

    func playBackgroundMusic() {
        // Try MIDI file first
        if playMIDIFileIfAvailable() {
            return
        }
    }

    private func playMIDIFileIfAvailable() -> Bool {
        // Shuffle the MIDI files array to play a random song each time
        let shuffledFiles = AudioConfig.midiFiles.shuffled()

        for filename in shuffledFiles {
            if midiPlayer.playMIDIFile(named: filename) {
                print("🎵 Playing random MIDI: \(filename)")
                return true
            }
        }

        return false
    }

    func stopBackgroundMusic() {
        backgroundMusicTimer?.invalidate()
        backgroundMusicTimer = nil
        midiPlayer.stop()
    }

    // MARK: - Sound Effects

    func generatePickupBeep() -> SKAction {
        return createSoundAction(for: "pickup")
    }

    func generatePlaceThud() -> SKAction {
        return createSoundAction(for: "place")
    }

    func generateClearChime() -> SKAction {
        // Play twice for emphasis
        return SKAction.sequence([
            createSoundAction(for: "clear"),
            SKAction.wait(forDuration: 0.1),
            createSoundAction(for: "clear")
        ])
    }

    func generateGameOverSound() -> SKAction {
        return SKAction.group([
            createSoundAction(for: "gameover"),
            SKAction.run { AudioServicesPlaySystemSound(kSystemSoundID_Vibrate) }
        ])
    }

    private func createSoundAction(for effect: String) -> SKAction {
        return SKAction.run { [weak self] in
            if let soundID = self?.soundEffects[effect] {
                AudioServicesPlaySystemSound(soundID)
            }
        }
    }

    // MARK: - Volume Control

    func setMusicVolume(_ volume: Float) {
        midiPlayer.setVolume(volume)
    }

    func setSoundEffectsEnabled(_ enabled: Bool) {
        // Store preference for sound effects
        UserDefaults.standard.set(enabled, forKey: "soundEffectsEnabled")
    }

    var soundEffectsEnabled: Bool {
        return UserDefaults.standard.bool(forKey: "soundEffectsEnabled") != false
    }
}
