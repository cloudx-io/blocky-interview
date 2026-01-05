//
//  MIDIPlayer.swift
//  JimsGame
//
//  Plays MIDI files using AVAudioSequencer with built-in iOS synthesizer
//

import AVFoundation
import Foundation

class MIDIPlayer {
    private var audioEngine: AVAudioEngine?
    private var samplerNode: AVAudioUnitSampler?
    private var sequencer: AVAudioSequencer?
    private var currentMIDIURL: URL?
    private var playbackTimer: Timer?
    private let sequencerLock = NSLock()

    // Playback speed multiplier from AudioConfig
    var tempoMultiplier: Float {
        return AudioConfig.tempoMultiplier
    }

    init() {
        setupAudioEngine()
    }

    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        samplerNode = AVAudioUnitSampler()

        guard let engine = audioEngine, let sampler = samplerNode else { return }

        engine.attach(sampler)
        engine.connect(sampler, to: engine.mainMixerNode, format: nil)

        // Set volume from AudioConfig
        sampler.volume = AudioConfig.midiSamplerVolume

        do {
            try engine.start()
            print("✅ Audio engine started")
        } catch {
            print("❌ Error starting audio engine: \(error)")
        }
    }

    func playMIDIFile(named filename: String, fileExtension: String = "mid") -> Bool {
        // First check if file exists in bundle
        if let midiFileURL = Bundle.main.url(forResource: filename, withExtension: fileExtension) {
            playMIDIFile(at: midiFileURL)
            return true
        }

        // Check if file exists in project directory (development only)
        let projectPath = "/Users/jim/src/JimsGame/JimsGame/\(filename).\(fileExtension)"
        let fileURL = URL(fileURLWithPath: projectPath)

        if FileManager.default.fileExists(atPath: projectPath) {
            playMIDIFile(at: fileURL)
            return true
        }

        print("❌ MIDI file '\(filename)' not found")
        return false
    }

    func playMIDIFile(at url: URL) {
        guard let sampler = samplerNode else {
            print("❌ Sampler node is nil")
            return
        }

        // Store URL for looping
        currentMIDIURL = url

        playWithSequencer(url: url)
    }

    private func playWithSequencer(url: URL) {
        // Ensure we're on the main thread for all sequencer operations
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            // Lock to prevent race conditions with timer
            self.sequencerLock.lock()

            // Stop and clean up any existing playback FIRST
            self.playbackTimer?.invalidate()
            self.playbackTimer = nil
            self.sequencer?.stop()
            self.sequencer = nil

            self.sequencerLock.unlock()

            guard let engine = self.audioEngine, let sampler = self.samplerNode else {
                return
            }

            // Create sequencer attached to our audio engine
            self.sequencer = AVAudioSequencer(audioEngine: engine)

            guard let seq = self.sequencer else {
                return
            }

            do {
                // Load the MIDI file
                try seq.load(from: url, options: [])

                // Connect all tracks to the sampler
                for track in seq.tracks {
                    track.destinationAudioUnit = sampler
                }

                // Apply tempo multiplier
                seq.rate = self.tempoMultiplier

                // Prepare and start
                seq.prepareToPlay()
                try seq.start()

                // Monitor playback to detect when song finishes
                self.startPlaybackMonitoring()

            } catch {
                print("❌ MIDI sequencer error: \(error.localizedDescription)")
            }
        }
    }

    private func startPlaybackMonitoring() {
        // Get the total length in beats from the longest track
        guard let seq = sequencer,
              let longestTrack = seq.tracks.max(by: { $0.lengthInBeats < $1.lengthInBeats }) else {
            return
        }
        let totalBeats = longestTrack.lengthInBeats

        // Poll the sequencer position every 0.1 seconds on main thread
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }

            // Safely access sequencer with lock
            self.sequencerLock.lock()
            let seq = self.sequencer
            let url = self.currentMIDIURL
            self.sequencerLock.unlock()

            guard let seq = seq, let url = url else {
                timer.invalidate()
                return
            }

            // Check if playback has finished (position has reached or passed the end)
            if !seq.isPlaying || seq.currentPositionInBeats >= totalBeats {
                // Song finished, restart it
                timer.invalidate()
                self.playWithSequencer(url: url)
            }
        }
    }

    func stop() {
        currentMIDIURL = nil // Clear the URL to stop looping
        playbackTimer?.invalidate()
        playbackTimer = nil
        sequencer?.stop()
    }

    func setVolume(_ volume: Float) {
        samplerNode?.volume = volume
    }
}
