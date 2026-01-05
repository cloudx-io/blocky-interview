//
//  GameStats.swift
//  JimsGame
//
//  Manages game statistics and high scores
//

import Foundation

class GameStats {
    static let shared = GameStats()

    private let defaults = UserDefaults.standard

    // Keys for UserDefaults
    private enum Keys {
        static let highScore = "highScore"
        static let totalBlocksPlaced = "totalBlocksPlaced"
        static let gamesPlayed = "gamesPlayed"
    }

    // MARK: - High Score

    var highScore: Int {
        get { defaults.integer(forKey: Keys.highScore) }
        set { defaults.set(newValue, forKey: Keys.highScore) }
    }

    func checkAndUpdateHighScore(_ score: Int) -> Bool {
        if score > highScore {
            highScore = score
            return true // New high score!
        }
        return false
    }

    // MARK: - Statistics

    var totalBlocksPlaced: Int {
        get { defaults.integer(forKey: Keys.totalBlocksPlaced) }
        set { defaults.set(newValue, forKey: Keys.totalBlocksPlaced) }
    }

    var gamesPlayed: Int {
        get { defaults.integer(forKey: Keys.gamesPlayed) }
        set { defaults.set(newValue, forKey: Keys.gamesPlayed) }
    }

    func incrementBlocksPlaced() {
        totalBlocksPlaced += 1
    }

    func incrementGamesPlayed() {
        gamesPlayed += 1
    }

    // MARK: - Reset

    func resetAllStats() {
        highScore = 0
        totalBlocksPlaced = 0
        gamesPlayed = 0
    }

    private init() {
        // Private initializer for singleton
    }
}
