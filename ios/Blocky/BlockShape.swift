//
//  BlockShape.swift
//  JimsGame
//
//  Block shapes and configurations for Block Blast game
//

import SpriteKit

struct BlockShape {
    let pattern: [[Bool]]
    let color: UIColor
    let id: Int

    static let shapes: [BlockShape] = [
        // Single block
        BlockShape(pattern: [[true]], color: .systemYellow, id: 1),

        // 2x2 square
        BlockShape(pattern: [
            [true, true],
            [true, true]
        ], color: .systemBlue, id: 2),

        // 3x3 square
        BlockShape(pattern: [
            [true, true, true],
            [true, true, true],
            [true, true, true]
        ], color: .systemPurple, id: 3),

        // Horizontal line (3)
        BlockShape(pattern: [[true, true, true]], color: .systemGreen, id: 4),

        // Vertical line (3)
        BlockShape(pattern: [
            [true],
            [true],
            [true]
        ], color: .systemGreen, id: 5),

        // L shape
        BlockShape(pattern: [
            [true, false],
            [true, false],
            [true, true]
        ], color: .systemOrange, id: 6),

        // Reverse L
        BlockShape(pattern: [
            [false, true],
            [false, true],
            [true, true]
        ], color: .systemOrange, id: 7),

        // T shape
        BlockShape(pattern: [
            [true, true, true],
            [false, true, false]
        ], color: .systemRed, id: 8),

        // Small L
        BlockShape(pattern: [
            [true, false],
            [true, true]
        ], color: .systemTeal, id: 9),

        // 2x1 horizontal
        BlockShape(pattern: [[true, true]], color: .systemCyan, id: 10),

        // 2x1 vertical
        BlockShape(pattern: [
            [true],
            [true]
        ], color: .systemCyan, id: 11)
    ]

    static func randomShape() -> BlockShape {
        return shapes.randomElement()!
    }

    var width: Int {
        return pattern[0].count
    }

    var height: Int {
        return pattern.count
    }
}

class BlockPiece: SKNode {
    let shape: BlockShape
    var blocks: [[SKSpriteNode?]]
    let blockSize: CGFloat
    var gridPosition: (row: Int, col: Int)?
    var originalPosition: CGPoint?

    init(shape: BlockShape, blockSize: CGFloat) {
        self.shape = shape
        self.blockSize = blockSize
        self.blocks = Array(repeating: Array(repeating: nil, count: shape.width), count: shape.height)

        super.init()

        createBlocks()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func createBlocks() {
        for row in 0..<shape.height {
            for col in 0..<shape.width {
                if shape.pattern[row][col] {
                    // Use 3D blocks for draggable pieces too
                    let block3D = Block3D(size: CGSize(width: blockSize - 2, height: blockSize - 2), color: shape.color)
                    block3D.position = CGPoint(
                        x: CGFloat(col) * blockSize,
                        y: -CGFloat(row) * blockSize
                    )
                    addChild(block3D)

                    // Keep SKSpriteNode reference for compatibility
                    let block = SKSpriteNode(color: shape.color, size: CGSize(width: blockSize - 2, height: blockSize - 2))
                    block.alpha = 0
                    blocks[row][col] = block
                }
            }
        }
    }

    override func setScale(_ scale: CGFloat) {
        xScale = scale
        yScale = scale
    }
}