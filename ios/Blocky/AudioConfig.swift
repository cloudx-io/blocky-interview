//
//  AudioConfig.swift
//  JimsGame
//
//  Configuration for audio settings and preferences
//

import Foundation
import AudioToolbox

struct AudioConfig {
    // MARK: - Music Settings

    /// List of MIDI files to try playing, in order of preference
    static let midiFiles = [
        "ff1underwaterpalace",
        "tantegel-castle"
    ]

    /// Default music volume (0.0 - 1.0)
    static let defaultMusicVolume: Float = 0.7

    /// MIDI sampler volume (0.0 - 1.0)
    static let midiSamplerVolume: Float = 0.3

    /// Playback speed multiplier (1.0 = normal, 1.5 = 50% faster, 2.0 = double speed)
    static let tempoMultiplier: Float = 1.0

    /// Duration of programmatic music loop in seconds
    static let programmaticMusicLoopDuration: Double = 8.0

    // MARK: - Sound Effect Settings

    /// System sound IDs for different game actions
    enum SystemSound: SystemSoundID {
        case pickup = 1306      // Light click/tap (more subtle)
        case place = 1105       // Same light click for placement
        case clear = 1057       // Anticipate.caf - more rewarding sound
        case gameOver = 1053    // Jbl_begin.caf - distinct failure sound
    }

    /// Default sound effects volume (0.0 - 1.0)
    static let defaultEffectsVolume: Float = 0.8

    /// Whether to vibrate on game over
    static let vibrateOnGameOver = true

    /// Delay between double sound effects (in seconds)
    static let doubleSoundDelay: Double = 0.1

    // MARK: - User Preferences Keys

    struct PreferenceKeys {
        static let musicEnabled = "musicEnabled"
        static let soundEffectsEnabled = "soundEffectsEnabled"
        static let musicVolume = "musicVolume"
        static let effectsVolume = "effectsVolume"
    }

    // MARK: - Helper Methods

    static func isMusicEnabled() -> Bool {
        return UserDefaults.standard.object(forKey: PreferenceKeys.musicEnabled) as? Bool ?? true
    }

    static func setSoundEffectsEnabled(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: PreferenceKeys.soundEffectsEnabled)
    }

    static func isSoundEffectsEnabled() -> Bool {
        return UserDefaults.standard.object(forKey: PreferenceKeys.soundEffectsEnabled) as? Bool ?? true
    }

    static func getMusicVolume() -> Float {
        return UserDefaults.standard.object(forKey: PreferenceKeys.musicVolume) as? Float ?? defaultMusicVolume
    }

    static func setMusicVolume(_ volume: Float) {
        UserDefaults.standard.set(volume, forKey: PreferenceKeys.musicVolume)
    }
}
