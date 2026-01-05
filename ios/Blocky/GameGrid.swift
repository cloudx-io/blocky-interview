//
//  GameGrid.swift
//  JimsGame
//
//  Grid management for Block Blast game
//

import SpriteKit

class GameGrid: SKNode {
    let rows = 10
    let cols = 10
    let blockSize: CGFloat

    var grid: [[Bool]]
    var gridBlocks: [[SKSpriteNode?]]

    init(blockSize: CGFloat = 40) {
        self.blockSize = blockSize
        self.grid = Array(repeating: Array(repeating: false, count: cols), count: rows)
        self.gridBlocks = Array(repeating: Array(repeating: nil, count: cols), count: rows)

        super.init()

        drawGrid()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func drawGrid() {
        // Draw grid background
        let gridBackground = SKSpriteNode(
            color: UIColor(white: 0.08, alpha: 1.0),
            size: CGSize(width: CGFloat(cols) * blockSize, height: CGFloat(rows) * blockSize)
        )
        gridBackground.position = CGPoint(
            x: CGFloat(cols) * blockSize / 2,
            y: -CGFloat(rows) * blockSize / 2
        )
        addChild(gridBackground)

        // Draw grid cells with alternating subtle colors (checkerboard pattern)
        for row in 0..<rows {
            for col in 0..<cols {
                let isEven = (row + col) % 2 == 0
                let cellColor = isEven ? UIColor(white: 0.12, alpha: 1.0) : UIColor(white: 0.10, alpha: 1.0)

                let cell = SKSpriteNode(
                    color: cellColor,
                    size: CGSize(width: blockSize - 1, height: blockSize - 1)
                )
                cell.position = CGPoint(
                    x: CGFloat(col) * blockSize + blockSize / 2,
                    y: -CGFloat(row) * blockSize - blockSize / 2
                )
                cell.zPosition = 0
                addChild(cell)
            }
        }

        // Draw horizontal grid lines between cells (skip top and bottom edges)
        for row in 1..<rows {
            let line = SKShapeNode(rect: CGRect(x: 0, y: 0, width: CGFloat(cols) * blockSize, height: 1))
            line.fillColor = UIColor(white: 0.3, alpha: 1.0)
            line.strokeColor = .clear
            line.position = CGPoint(x: 0, y: -CGFloat(row) * blockSize)
            line.zPosition = 2
            addChild(line)
        }

        // Draw vertical grid lines between cells (skip left and right edges)
        for col in 1..<cols {
            let line = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 1, height: -CGFloat(rows) * blockSize))
            line.fillColor = UIColor(white: 0.3, alpha: 1.0)
            line.strokeColor = .clear
            line.position = CGPoint(x: CGFloat(col) * blockSize, y: 0)
            line.zPosition = 2
            addChild(line)
        }

        // Draw grid border
        let borderNode = SKShapeNode(rect: CGRect(
            x: 0,
            y: -CGFloat(rows) * blockSize,
            width: CGFloat(cols) * blockSize,
            height: CGFloat(rows) * blockSize
        ))
        borderNode.strokeColor = UIColor(white: 0.6, alpha: 1.0)
        borderNode.lineWidth = 3
        borderNode.fillColor = .clear
        borderNode.zPosition = 3
        addChild(borderNode)
    }

    func canPlaceShape(_ shape: BlockShape, at position: (row: Int, col: Int)) -> Bool {
        for row in 0..<shape.height {
            for col in 0..<shape.width {
                if shape.pattern[row][col] {
                    let gridRow = position.row + row
                    let gridCol = position.col + col

                    if gridRow < 0 || gridRow >= rows || gridCol < 0 || gridCol >= cols {
                        return false
                    }

                    if grid[gridRow][gridCol] {
                        return false
                    }
                }
            }
        }
        return true
    }

    func placeShape(_ shape: BlockShape, at position: (row: Int, col: Int), color: UIColor) {
        for row in 0..<shape.height {
            for col in 0..<shape.width {
                if shape.pattern[row][col] {
                    let gridRow = position.row + row
                    let gridCol = position.col + col

                    grid[gridRow][gridCol] = true

                    // Use 3D block instead of plain sprite
                    let block3D = Block3D(size: CGSize(width: blockSize - 4, height: blockSize - 4), color: color)
                    block3D.position = CGPoint(
                        x: CGFloat(gridCol) * blockSize + blockSize / 2,
                        y: -CGFloat(gridRow) * blockSize - blockSize / 2
                    )
                    block3D.zPosition = 100

                    // Add shimmer effect to some blocks randomly
                    if Int.random(in: 0...10) > 7 {
                        block3D.addShimmerEffect()
                    }

                    addChild(block3D)

                    // Store reference as SKSpriteNode for compatibility
                    let blockSprite = SKSpriteNode(color: color, size: CGSize(width: blockSize - 4, height: blockSize - 4))
                    blockSprite.position = block3D.position
                    blockSprite.alpha = 0
                    addChild(blockSprite)
                    gridBlocks[gridRow][gridCol] = blockSprite

                    // Link the 3D block to the sprite for removal
                    blockSprite.userData = NSMutableDictionary()
                    blockSprite.userData?["block3D"] = block3D
                }
            }
        }
    }

    func checkAndClearLines() -> Int {
        var clearedLines = 0
        var rowsToClear: [Int] = []
        var colsToClear: [Int] = []

        // Check rows
        for row in 0..<rows {
            var fullRow = true
            for col in 0..<cols {
                if !grid[row][col] {
                    fullRow = false
                    break
                }
            }
            if fullRow {
                rowsToClear.append(row)
            }
        }

        // Check columns
        for col in 0..<cols {
            var fullCol = true
            for row in 0..<rows {
                if !grid[row][col] {
                    fullCol = false
                    break
                }
            }
            if fullCol {
                colsToClear.append(col)
            }
        }

        // Clear rows with exciting animation
        for (index, row) in rowsToClear.enumerated() {
            for col in 0..<cols {
                if let block = gridBlocks[row][col] {
                    animateBlockRemoval(block: block, delay: Double(col) * 0.03 + Double(index) * 0.1)

                    // Also remove the 3D block
                    if let block3D = block.userData?["block3D"] as? Block3D {
                        animateBlockRemoval3D(block: block3D, delay: Double(col) * 0.03 + Double(index) * 0.1)
                    }

                    grid[row][col] = false
                    gridBlocks[row][col] = nil
                }
            }
            clearedLines += 1
        }

        // Clear columns with exciting animation
        for (index, col) in colsToClear.enumerated() {
            var alreadyCleared = false
            for row in 0..<rows {
                // Don't double-count if this cell was already cleared by a row
                if rowsToClear.contains(row) {
                    alreadyCleared = true
                }

                if let block = gridBlocks[row][col] {
                    animateBlockRemoval(block: block, delay: Double(row) * 0.03 + Double(index) * 0.1)

                    // Also remove the 3D block
                    if let block3D = block.userData?["block3D"] as? Block3D {
                        animateBlockRemoval3D(block: block3D, delay: Double(row) * 0.03 + Double(index) * 0.1)
                    }

                    grid[row][col] = false
                    gridBlocks[row][col] = nil
                }
            }
            if !alreadyCleared {
                clearedLines += 1
            }
        }

        // Add screen shake effect if lines were cleared
        if clearedLines > 0 {
            addScreenShake()
        }

        return clearedLines
    }

    private func animateBlockRemoval3D(block: Block3D, delay: TimeInterval) {
        // Animate the 3D block with exciting effects
        let wait = SKAction.wait(forDuration: delay)
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.1)
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 0.3)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let scaleDown = SKAction.scale(to: 0, duration: 0.3)

        let animationGroup = SKAction.group([rotate, fadeOut, scaleDown])
        let sequence = SKAction.sequence([wait, scaleUp, animationGroup, SKAction.removeFromParent()])

        block.run(sequence)
    }

    private func animateBlockRemoval(block: SKSpriteNode, delay: TimeInterval) {
        // Create particle explosion effect
        if let particles = SKEmitterNode(fileNamed: "BlockExplosion") {
            particles.position = block.position
            particles.particleColor = block.color
            particles.particleColorBlendFactor = 1.0
            addChild(particles)

            let removeParticles = SKAction.sequence([
                SKAction.wait(forDuration: 1.0),
                SKAction.removeFromParent()
            ])
            particles.run(removeParticles)
        } else {
            // Fallback particle effect if no particle file exists
            createManualParticleEffect(at: block.position, color: block.color)
        }

        // Animate the block with exciting effects
        let wait = SKAction.wait(forDuration: delay)
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.1)
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 0.3)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let scaleDown = SKAction.scale(to: 0, duration: 0.3)
        let colorize = SKAction.colorize(with: .white, colorBlendFactor: 1.0, duration: 0.1)

        let animationGroup = SKAction.group([rotate, fadeOut, scaleDown])
        let sequence = SKAction.sequence([wait, colorize, scaleUp, animationGroup, SKAction.removeFromParent()])

        block.run(sequence)
    }

    private func createManualParticleEffect(at position: CGPoint, color: UIColor) {
        // Create manual particle effect without .sks file
        for _ in 0..<8 {
            let particle = SKSpriteNode(color: color, size: CGSize(width: 8, height: 8))
            particle.position = position
            addChild(particle)

            let randomX = CGFloat.random(in: -100...100)
            let randomY = CGFloat.random(in: -100...100)
            let moveAction = SKAction.move(by: CGVector(dx: randomX, dy: randomY), duration: 0.5)
            let fadeOut = SKAction.fadeOut(withDuration: 0.5)
            let scale = SKAction.scale(to: 0, duration: 0.5)
            let group = SKAction.group([moveAction, fadeOut, scale])
            let sequence = SKAction.sequence([group, SKAction.removeFromParent()])

            particle.run(sequence)
        }
    }

    private func addScreenShake() {
        let shake1 = SKAction.move(by: CGVector(dx: 5, dy: 5), duration: 0.05)
        let shake2 = SKAction.move(by: CGVector(dx: -10, dy: -10), duration: 0.05)
        let shake3 = SKAction.move(by: CGVector(dx: 10, dy: 10), duration: 0.05)
        let shake4 = SKAction.move(by: CGVector(dx: -5, dy: -5), duration: 0.05)
        let shakeSequence = SKAction.sequence([shake1, shake2, shake3, shake4])

        parent?.run(shakeSequence)
    }

    func gridPositionFor(scenePosition: CGPoint) -> (row: Int, col: Int)? {
        let localPos = convert(scenePosition, from: parent!)

        let col = Int(localPos.x / blockSize)
        let row = Int(-localPos.y / blockSize)

        if row >= 0 && row < rows && col >= 0 && col < cols {
            return (row: row, col: col)
        }

        return nil
    }

    func scenePositionFor(gridPosition: (row: Int, col: Int)) -> CGPoint {
        let x = CGFloat(gridPosition.col) * blockSize + blockSize / 2
        let y = -CGFloat(gridPosition.row) * blockSize - blockSize / 2
        return convert(CGPoint(x: x, y: y), to: parent!)
    }

    func hasAvailableMove(for shapes: [BlockShape]) -> Bool {
        for shape in shapes {
            for row in 0..<rows {
                for col in 0..<cols {
                    if canPlaceShape(shape, at: (row: row, col: col)) {
                        return true
                    }
                }
            }
        }
        return false
    }
}
