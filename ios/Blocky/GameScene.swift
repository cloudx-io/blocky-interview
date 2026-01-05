//
//  GameScene.swift
//  Blocky
//
//  Created by Jim P on 9/23/25.
//

import SpriteKit
import GameplayKit

class GameScene: SKScene {

    private var gameGrid: GameGrid!
    private var currentBlocks: [BlockPiece] = []
    private var draggedBlock: BlockPiece?
    private var dragPreview: PreviewNode?
    private var score = 0
    private var blocksPlaced = 0
    private var scoreLabel: SKLabelNode!
    private var highScoreLabel: SKLabelNode!
    private var gameOverLabel: SKLabelNode!
    private var restartButton: SKLabelNode!
    private var blockSpawnArea: SKNode!
    private var spaceBackground: SpaceBackground!
    private var timerLabel: SKLabelNode!
    private var timeRemaining: Int = 60
    private var bonusTimePerClear: Int = 30  // Starts at 30, decreases by 1 each spawn (min 10)
    private var countdownTimer: Timer?

    // Track the initial grab offset so piece doesn't jump
    private var grabOffset: CGPoint = .zero
    
    // Dynamic sizing based on device screen
    private var dynamicBlockSize: CGFloat {
        // Calculate available space for the grid
        let topSpace: CGFloat = 70 + 60 // Safe area + score space
        let bottomPercentage: CGFloat = frame.height < 700 ? 0.25 : 0.20
        let bottomSpace: CGFloat = frame.height * bottomPercentage
        
        let availableHeight = frame.height - topSpace - bottomSpace
        let availableWidth = frame.width - 60 // Side padding
        
        // Grid is 10x10, calculate max block size that fits
        let maxBlockSizeFromHeight = availableHeight / 10
        let maxBlockSizeFromWidth = availableWidth / 10
        
        // Use the smaller value and clamp between reasonable bounds
        let calculatedSize = min(maxBlockSizeFromHeight, maxBlockSizeFromWidth)
        return max(30, min(45, calculatedSize))
    }

    override func didMove(to view: SKView) {
        backgroundColor = UIColor.black

        setupSpaceBackground()
        setupGrid()
        setupUI()
        positionScoreLabel()
        positionTimerLabel()
        spawnNewBlocks()

        // Start background music
        SoundManager.shared.playBackgroundMusic()
    }

    private func setupSpaceBackground() {
        spaceBackground = SpaceBackground()
        spaceBackground.position = CGPoint(x: frame.midX, y: frame.midY)
        addChild(spaceBackground)
    }

    private func setupGrid() {
        // Use dynamic block size for better device compatibility
        gameGrid = GameGrid(blockSize: dynamicBlockSize)
        
        // Calculate grid dimensions
        let gridWidth = CGFloat(gameGrid.cols) * gameGrid.blockSize
        let gridHeight = CGFloat(gameGrid.rows) * gameGrid.blockSize
        
        // Define spacing constraints
        let topSafeArea: CGFloat = 70 // Status bar + notch
        let scoreSpace: CGFloat = 60 // Space for score label
        
        // Calculate boundaries
        let topBoundary = frame.maxY - topSafeArea - scoreSpace
        
        // Bottom boundary: Reserve space at bottom for spawn area
        let bottomPercentage: CGFloat = frame.height < 700 ? 0.25 : 0.20
        let spawnAreaReservedSpace: CGFloat = frame.height * bottomPercentage
        let bottomBoundary = frame.minY + spawnAreaReservedSpace
        
        // Calculate where the grid's visual center should be
        let availableSpace = topBoundary - bottomBoundary
        let desiredVisualCenterY = bottomBoundary + availableSpace / 2
        
        // Grid's origin is at top-left, extends downward
        let gridOriginY = desiredVisualCenterY + gridHeight / 2
        
        // Ensure grid doesn't exceed boundaries
        let gridTop = gridOriginY
        let gridBottom = gridOriginY - gridHeight
        
        // Safety check: if grid doesn't fit, adjust it to fit
        let finalGridOriginY: CGFloat
        if gridTop > topBoundary {
            finalGridOriginY = topBoundary
        } else if gridBottom < bottomBoundary {
            finalGridOriginY = bottomBoundary + gridHeight
        } else {
            finalGridOriginY = gridOriginY
        }
        
        gameGrid.position = CGPoint(
            x: frame.midX - gridWidth / 2,
            y: finalGridOriginY
        )
        addChild(gameGrid)
    }

    private func setupUI() {
        // Scale font size based on screen size
        let baseFontSize: CGFloat = 32
        let scaleFactor = min(frame.width / 375, frame.height / 667) // Based on iPhone 8 as reference

        // Create score label (position will be set later relative to grid)
        scoreLabel = SKLabelNode(fontNamed: "Courier-Bold")
        scoreLabel.text = "SCORE 0"
        scoreLabel.fontSize = (baseFontSize * 0.6) * scaleFactor
        scoreLabel.horizontalAlignmentMode = .left
        addChild(scoreLabel)

        // Create high score label
        highScoreLabel = SKLabelNode(fontNamed: "Courier-Bold")
        highScoreLabel.text = "HI-SCORE \(GameStats.shared.highScore)"
        highScoreLabel.fontSize = (baseFontSize * 0.6) * scaleFactor
        highScoreLabel.fontColor = .yellow
        highScoreLabel.horizontalAlignmentMode = .right
        addChild(highScoreLabel)

        // Create timer label (will be positioned near blocks at bottom)
        timerLabel = SKLabelNode(fontNamed: "Courier-Bold")
        timerLabel.text = ":60 LEFT"
        timerLabel.fontSize = (baseFontSize * 0.6) * scaleFactor
        timerLabel.fontColor = .cyan
        timerLabel.horizontalAlignmentMode = .right
        addChild(timerLabel)

        // Block spawn area - positioned centered between grid bottom and screen bottom
        let gridHeight = CGFloat(gameGrid.rows) * gameGrid.blockSize
        let gridBottom = gameGrid.position.y - gridHeight
        
        let screenBottom = frame.minY
        let availableSpace = gridBottom - screenBottom
        
        // Estimate piece height (approximately 3-4 blocks tall at most)
        let estimatedPieceHeight = gameGrid.blockSize * 4
        
        blockSpawnArea = SKNode()
        blockSpawnArea.position = CGPoint(
            x: frame.midX,
            y: screenBottom + availableSpace / 2 + estimatedPieceHeight / 4
        )
        addChild(blockSpawnArea)

        // Game over label (hidden initially)
        gameOverLabel = SKLabelNode(fontNamed: "Helvetica-Bold")
        gameOverLabel.text = "GAME OVER"
        gameOverLabel.fontSize = 48 * scaleFactor
        gameOverLabel.fontColor = .red
        gameOverLabel.position = CGPoint(x: frame.midX, y: frame.midY)
        gameOverLabel.isHidden = true
        addChild(gameOverLabel)

        // Restart button (hidden initially)
        restartButton = SKLabelNode(fontNamed: "Helvetica")
        restartButton.text = "Tap to Restart"
        restartButton.fontSize = 24 * scaleFactor
        restartButton.position = CGPoint(x: frame.midX, y: frame.midY - 50)
        restartButton.isHidden = true
        restartButton.name = "restartButton"
        addChild(restartButton)
    }
    
    private func positionScoreLabel() {
        let gridTopY = gameGrid.position.y

        let topSafeArea: CGFloat = 70
        let topOfAvailableSpace = frame.maxY - topSafeArea
        let spaceAboveGrid = topOfAvailableSpace - gridTopY

        let scoreToGridGap = max(40, spaceAboveGrid / 2)
        let scoreY = gridTopY + scoreToGridGap

        let padding: CGFloat = 20
        scoreLabel.position = CGPoint(
            x: frame.minX + padding,
            y: scoreY
        )

        highScoreLabel.position = CGPoint(
            x: frame.maxX - padding,
            y: scoreY
        )
    }

    private func positionTimerLabel() {
        let gridHeight = CGFloat(gameGrid.rows) * gameGrid.blockSize
        let gridBottom = gameGrid.position.y - gridHeight

        let timerY = gridBottom - 40
        let padding: CGFloat = 20

        timerLabel.position = CGPoint(
            x: frame.maxX - padding,
            y: timerY
        )
    }

    private func spawnNewBlocks() {
        // Clear old blocks
        for block in currentBlocks {
            block.removeFromParent()
        }
        currentBlocks.removeAll()

        // Add bonus time for clearing this set (capped at 60 seconds max)
        timeRemaining = min(60, timeRemaining + bonusTimePerClear)

        // Decrease bonus time for next spawn, minimum 10 seconds
        if bonusTimePerClear > 10 {
            bonusTimePerClear -= 1
        }

        updateTimerDisplay()

        // Start countdown timer if not already running
        if countdownTimer == nil {
            startCountdownTimer()
        }

        // Spawn 3 new blocks with dynamic spacing based on screen width
        let availableWidth = frame.width - 40 // Padding on sides
        let blockSpacing: CGFloat = availableWidth / 3
        let startX = -blockSpacing

        for i in 0..<3 {
            let shape = BlockShape.randomShape()
            let block = BlockPiece(shape: shape, blockSize: gameGrid.blockSize)
            block.position = CGPoint(x: startX + CGFloat(i) * blockSpacing, y: 0)

            block.setScale(0.85)
            block.originalPosition = block.position
            blockSpawnArea.addChild(block)
            currentBlocks.append(block)
        }
    }

    private func startCountdownTimer() {
        countdownTimer?.invalidate()

        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }

            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
                self.updateTimerDisplay()

                // Flash red when under 10 seconds
                if self.timeRemaining <= 10 {
                    self.timerLabel.fontColor = self.timeRemaining % 2 == 0 ? .red : .white
                }
            } else {
                self.countdownTimer?.invalidate()
                self.gameOver()
            }
        }
    }

    private func updateTimerDisplay() {
        timerLabel.text = String(format: ":%02d LEFT", timeRemaining)

        if timeRemaining > 30 {
            timerLabel.fontColor = .cyan
        } else if timeRemaining > 10 {
            timerLabel.fontColor = .yellow
        } else {
            timerLabel.fontColor = .red
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodesAtPoint = nodes(at: location)
        
        // Check for restart button
        if nodesAtPoint.first(where: { $0.name == "restartButton" }) != nil, !restartButton.isHidden {
            restartGame()
            return
        }

        // Check for block pieces in spawn area with EXPANDED TOUCH TARGET
        let touchLocation = touch.location(in: blockSpawnArea)
        for block in currentBlocks {
            let expandedTouchRadius: CGFloat = 30

            let blockBounds = block.calculateAccumulatedFrame()
            let expandedBounds = blockBounds.insetBy(dx: -expandedTouchRadius, dy: -expandedTouchRadius)

            if expandedBounds.contains(touchLocation) {
                draggedBlock = block
                block.setScale(1.0)
                block.zPosition = 100

                grabOffset = CGPoint(
                    x: touchLocation.x - block.position.x,
                    y: touchLocation.y - block.position.y
                )

                run(SoundManager.shared.generatePickupBeep())
                break
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let dragged = draggedBlock else { return }

        let location = touch.location(in: blockSpawnArea)

        let piecePosition = CGPoint(
            x: location.x - grabOffset.x,
            y: location.y - grabOffset.y
        )

        dragged.position = piecePosition

        let scenePosition = blockSpawnArea.convert(piecePosition, to: self)

        dragPreview?.removeFromParent()
        dragPreview = nil

        if let gridPos = gameGrid.gridPositionFor(scenePosition: scenePosition) {
            let preview = PreviewNode(shape: dragged.shape, blockSize: gameGrid.blockSize)

            let x = CGFloat(gridPos.col) * gameGrid.blockSize + gameGrid.blockSize / 2
            let y = -CGFloat(gridPos.row) * gameGrid.blockSize - gameGrid.blockSize / 2
            preview.position = CGPoint(x: x, y: y)
            preview.zPosition = 50

            let isValid = gameGrid.canPlaceShape(dragged.shape, at: gridPos)
            preview.setValid(isValid)

            gameGrid.addChild(preview)
            dragPreview = preview

            dragged.alpha = 0.6
        } else {
            dragged.alpha = 1.0
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let dragged = draggedBlock else { return }

        let location = touch.location(in: blockSpawnArea)

        let piecePosition = CGPoint(
            x: location.x - grabOffset.x,
            y: location.y - grabOffset.y
        )

        let scenePosition = blockSpawnArea.convert(piecePosition, to: self)

        dragPreview?.removeFromParent()
        dragPreview = nil

        if let gridPos = gameGrid.gridPositionFor(scenePosition: scenePosition) {
            if gameGrid.canPlaceShape(dragged.shape, at: gridPos) {
                let gridLocalX = CGFloat(gridPos.col) * gameGrid.blockSize + gameGrid.blockSize / 2
                let gridLocalY = -CGFloat(gridPos.row) * gameGrid.blockSize - gameGrid.blockSize / 2
                let gridLocalPos = CGPoint(x: gridLocalX, y: gridLocalY)
                let worldPosition = gameGrid.convert(gridLocalPos, to: self)

                let snapAnimation = SKAction.move(to: worldPosition, duration: 0.1)

                dragged.removeFromParent()
                addChild(dragged)
                dragged.alpha = 1.0

                dragged.run(snapAnimation) { [weak self] in
                    guard let self = self else { return }

                    self.gameGrid.placeShape(dragged.shape, at: gridPos, color: dragged.shape.color)

                    self.blocksPlaced += 1
                    GameStats.shared.incrementBlocksPlaced()

                    self.run(SoundManager.shared.generatePlaceThud())

                    dragged.removeFromParent()
                    if let index = self.currentBlocks.firstIndex(of: dragged) {
                        self.currentBlocks.remove(at: index)
                    }

                    let clearedLines = self.gameGrid.checkAndClearLines()
                    if clearedLines > 0 {
                        self.run(SoundManager.shared.generateClearChime())

                        let comboPoints = Int(pow(3.0, Double(clearedLines - 1)) * 100)
                        self.score += comboPoints

                        self.updateScore()
                        self.showLineClearFeedback(lines: clearedLines)
                    }

                    self.score += 10
                    self.updateScore()

                    if self.currentBlocks.isEmpty {
                        self.spawnNewBlocks()
                    }

                    self.checkGameOver()
                }
            } else {
                returnBlockToOriginal(dragged)
            }
        } else {
            returnBlockToOriginal(dragged)
        }

        draggedBlock = nil
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let dragged = draggedBlock {
            returnBlockToOriginal(dragged)
            draggedBlock = nil
        }

        dragPreview?.removeFromParent()
        dragPreview = nil
    }

    private func returnBlockToOriginal(_ block: BlockPiece) {
        block.alpha = 1.0
        block.setScale(0.8)
        block.zPosition = 0
        if let originalPos = block.originalPosition {
            let moveBack = SKAction.move(to: originalPos, duration: 0.2)
            block.run(moveBack)
        }
    }

    private func updateScore() {
        scoreLabel.text = "SCORE \(score)"

        let scale = SKAction.scale(to: 1.2, duration: 0.1)
        let scaleBack = SKAction.scale(to: 1.0, duration: 0.1)
        scoreLabel.run(SKAction.sequence([scale, scaleBack]))
    }

    private func checkGameOver() {
        let availableShapes = currentBlocks.map { $0.shape }
        if !gameGrid.hasAvailableMove(for: availableShapes) {
            gameOver()
        }
    }

    private func gameOver() {
        countdownTimer?.invalidate()
        countdownTimer = nil

        GameStats.shared.incrementGamesPlayed()

        let isNewHighScore = GameStats.shared.checkAndUpdateHighScore(score)
        if isNewHighScore {
            highScoreLabel.text = "HI-SCORE \(score)"
        }

        run(SoundManager.shared.generateGameOverSound())

        gameGrid.isHidden = true
        blockSpawnArea.isHidden = true

        gameOverLabel.isHidden = false
        gameOverLabel.text = isNewHighScore ? "NEW HIGH SCORE!" : "GAME OVER"

        showGameOverStats(isNewHighScore: isNewHighScore)

        restartButton.isHidden = false
        restartButton.position = CGPoint(x: frame.midX, y: frame.midY - 120)
        restartButton.text = "Play Again"
    }

    private func showGameOverStats(isNewHighScore: Bool) {
        let statsContainer = SKNode()
        statsContainer.name = "gameOverStats"

        let yStart = frame.midY + 100
        let lineSpacing: CGFloat = 35

        let scoreLabel = SKLabelNode(fontNamed: "Courier-Bold")
        scoreLabel.text = "SCORE \(score)"
        scoreLabel.fontSize = 32
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: frame.midX, y: yStart)
        statsContainer.addChild(scoreLabel)

        let highScoreText = SKLabelNode(fontNamed: "Courier-Bold")
        if isNewHighScore {
            highScoreText.text = "*** NEW HI-SCORE ***"
            highScoreText.fontSize = 24
            highScoreText.fontColor = .yellow

            let pulse = SKAction.sequence([
                SKAction.scale(to: 1.2, duration: 0.3),
                SKAction.scale(to: 1.0, duration: 0.3)
            ])
            highScoreText.run(SKAction.repeatForever(pulse))
        } else {
            highScoreText.text = "HI-SCORE \(GameStats.shared.highScore)"
            highScoreText.fontSize = 22
            highScoreText.fontColor = .yellow
        }
        highScoreText.position = CGPoint(x: frame.midX, y: yStart - lineSpacing)
        statsContainer.addChild(highScoreText)

        let blocksLabel = SKLabelNode(fontNamed: "Courier")
        blocksLabel.text = "BLOCKS \(blocksPlaced)"
        blocksLabel.fontSize = 18
        blocksLabel.fontColor = .lightGray
        blocksLabel.position = CGPoint(x: frame.midX, y: yStart - lineSpacing * 2)
        statsContainer.addChild(blocksLabel)

        addChild(statsContainer)
    }

    private func restartGame() {
        childNode(withName: "gameOverStats")?.removeFromParent()

        gameGrid.isHidden = false
        blockSpawnArea.isHidden = false

        gameGrid.removeFromParent()
        setupGrid()

        score = 0
        blocksPlaced = 0
        bonusTimePerClear = 30
        timeRemaining = 60
        updateScore()
        updateTimerDisplay()

        gameOverLabel.isHidden = true
        restartButton.isHidden = true

        spawnNewBlocks()
    }

    private func showLineClearFeedback(lines: Int) {
        let comboLabel = SKLabelNode(fontNamed: "Courier-Bold")

        if lines == 1 {
            let messages = ["NICE!", "GOOD!", "SWEET!", "YEAH!"]
            comboLabel.text = messages.randomElement()!
            comboLabel.fontSize = 36
            comboLabel.fontColor = .yellow
        } else if lines == 2 {
            let messages = ["DOUBLE!", "GREAT!", "AWESOME!", "EXCELLENT!"]
            comboLabel.text = messages.randomElement()!
            comboLabel.fontSize = 42
            comboLabel.fontColor = .orange
        } else if lines == 3 {
            let messages = ["TRIPLE!", "AMAZING!", "FANTASTIC!", "INCREDIBLE!"]
            comboLabel.text = messages.randomElement()!
            comboLabel.fontSize = 48
            comboLabel.fontColor = .red
        } else {
            let messages = ["MEGA COMBO!", "UNSTOPPABLE!", "LEGENDARY!", "EPIC!"]
            comboLabel.text = messages.randomElement()!
            comboLabel.fontSize = 56
            comboLabel.fontColor = .purple
        }

        comboLabel.position = CGPoint(x: frame.midX, y: frame.midY + 200)
        comboLabel.zPosition = 1000
        addChild(comboLabel)

        let scaleUp = SKAction.scale(to: 1.5, duration: 0.2)
        let wait = SKAction.wait(forDuration: 0.3)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let moveUp = SKAction.moveBy(x: 0, y: 50, duration: 0.3)
        let group = SKAction.group([fadeOut, moveUp])
        let sequence = SKAction.sequence([scaleUp, wait, group, SKAction.removeFromParent()])

        comboLabel.setScale(0)
        comboLabel.run(sequence)

        if lines >= 3 {
            addRainbowFlash()
        }
    }

    private func addRainbowFlash() {
        let flash = SKSpriteNode(color: .white, size: self.size)
        flash.position = CGPoint(x: frame.midX, y: frame.midY)
        flash.zPosition = 999
        flash.alpha = 0
        addChild(flash)

        let colors: [UIColor] = [.red, .orange, .yellow, .green, .blue, .purple]
        var actions: [SKAction] = []

        for color in colors {
            let colorize = SKAction.colorize(with: color, colorBlendFactor: 1.0, duration: 0.05)
            let fadeIn = SKAction.fadeAlpha(to: 0.3, duration: 0.05)
            let group = SKAction.group([colorize, fadeIn])
            actions.append(group)
        }

        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        actions.append(fadeOut)
        actions.append(SKAction.removeFromParent())

        flash.run(SKAction.sequence(actions))
    }

    override func update(_ currentTime: TimeInterval) {
        // Called before each frame is rendered
    }
}

