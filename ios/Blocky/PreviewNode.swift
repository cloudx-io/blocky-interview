//
//  PreviewNode.swift
//  JimsGame
//
//  Ghost preview for block placement
//

import SpriteKit

class PreviewNode: SKNode {
    private var previewBlocks: [[SKSpriteNode?]]
    let shape: BlockShape
    let blockSize: CGFloat

    init(shape: BlockShape, blockSize: CGFloat) {
        self.shape = shape
        self.blockSize = blockSize
        self.previewBlocks = Array(repeating: Array(repeating: nil, count: shape.width), count: shape.height)

        super.init()

        createPreview()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func createPreview() {
        for row in 0..<shape.height {
            for col in 0..<shape.width {
                if shape.pattern[row][col] {
                    let block = SKSpriteNode(color: shape.color, size: CGSize(width: blockSize - 2, height: blockSize - 2))
                    block.position = CGPoint(
                        x: CGFloat(col) * blockSize,
                        y: -CGFloat(row) * blockSize
                    )
                    block.alpha = 0.4 // Slightly more visible

                    // Add border for better visibility with thicker lines
                    let border = SKShapeNode(rect: CGRect(x: -blockSize/2 + 1, y: -blockSize/2 + 1, width: blockSize - 2, height: blockSize - 2))
                    border.strokeColor = shape.color
                    border.lineWidth = 3 // Thicker for better visibility
                    border.fillColor = .clear
                    block.addChild(border)

                    addChild(block)
                    previewBlocks[row][col] = block
                }
            }
        }
    }

    func setValid(_ valid: Bool) {
        for row in previewBlocks {
            for block in row {
                if let block = block {
                    if valid {
                        block.color = shape.color
                        block.alpha = 0.6 // More visible when valid
                        if let border = block.children.first as? SKShapeNode {
                            border.strokeColor = .green
                            border.lineWidth = 4 // Thicker green border for valid placement
                            // Add slight glow effect for valid placement
                            border.glowWidth = 2.0
                        }
                    } else {
                        block.color = .red
                        block.alpha = 0.4 // More visible even when invalid
                        if let border = block.children.first as? SKShapeNode {
                            border.strokeColor = .red
                            border.lineWidth = 3
                            border.glowWidth = 0
                        }
                    }
                }
            }
        }
    }
}