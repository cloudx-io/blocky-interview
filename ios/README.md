# Blocky - iOS

A fun block puzzle game built with SpriteKit.

## About

Blocky is a Tetris-inspired puzzle game where you place blocks on a 10x10 grid. Clear rows and columns to score points and keep playing!

## Features

- **Drag and Drop Gameplay**: Pick up blocks and place them on the grid
- **Combo Scoring**: Clear multiple lines at once for bonus points
- **Time Challenge**: Race against the clock - each block placement gives you bonus time
- **High Score Tracking**: Beat your personal best
- **Space Theme**: Animated starfield background with shooting stars
- **MIDI Music**: Retro-style background music
- **Sound Effects**: Satisfying audio feedback for every action

## Requirements

- iOS 15.0+
- Xcode 15.0+
- Swift 5.0+

## Getting Started

1. Open `Blocky.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run (⌘R)

## How to Play

1. Drag blocks from the bottom of the screen
2. Drop them onto the 10x10 grid
3. Complete full rows or columns to clear them and score points
4. Game ends when no more blocks can be placed, or time runs out

## Project Structure

```
Blocky/
├── AppDelegate.swift       # App lifecycle
├── GameViewController.swift # View controller for SpriteKit scene
├── GameScene.swift         # Main game scene and logic
├── GameGrid.swift          # 10x10 grid management
├── BlockShape.swift        # Block piece definitions
├── Block3D.swift           # 3D-styled block rendering
├── PreviewNode.swift       # Placement preview ghost
├── SpaceBackground.swift   # Animated space background
├── GameStats.swift         # High score persistence
├── SoundManager.swift      # Audio management
├── MIDIPlayer.swift        # MIDI file playback
├── AudioConfig.swift       # Audio configuration
├── Assets.xcassets/        # App icons and colors
└── Base.lproj/             # Storyboards
```

