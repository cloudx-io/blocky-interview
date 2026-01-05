//
//  Block3D.swift
//  JimsGame
//
//  3D-styled blocks with lighting effects
//

import SpriteKit

class Block3D: SKNode {
    private let size: CGSize
    private let baseColor: UIColor

    init(size: CGSize, color: UIColor) {
        self.size = size
        self.baseColor = color
        super.init()

        createBlock()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func createBlock() {
        // Main block face
        let mainFace = SKSpriteNode(color: baseColor, size: size)
        mainFace.zPosition = 10
        addChild(mainFace)

        // Add gradient overlay for depth
        let gradientNode = createGradient()
        gradientNode.zPosition = 11
        addChild(gradientNode)

        // Top edge (lighter)
        let topEdge = SKSpriteNode(color: lightenColor(baseColor, by: 0.3),
                                   size: CGSize(width: size.width, height: 3))
        topEdge.position = CGPoint(x: 0, y: size.height/2 - 1.5)
        topEdge.zPosition = 12
        addChild(topEdge)

        // Left edge (lighter)
        let leftEdge = SKSpriteNode(color: lightenColor(baseColor, by: 0.2),
                                    size: CGSize(width: 3, height: size.height))
        leftEdge.position = CGPoint(x: -size.width/2 + 1.5, y: 0)
        leftEdge.zPosition = 12
        addChild(leftEdge)

        // Bottom edge (darker for shadow)
        let bottomEdge = SKSpriteNode(color: darkenColor(baseColor, by: 0.4),
                                      size: CGSize(width: size.width, height: 2))
        bottomEdge.position = CGPoint(x: 0, y: -size.height/2 + 1)
        bottomEdge.zPosition = 12
        addChild(bottomEdge)

        // Right edge (darker for shadow)
        let rightEdge = SKSpriteNode(color: darkenColor(baseColor, by: 0.3),
                                     size: CGSize(width: 2, height: size.height))
        rightEdge.position = CGPoint(x: size.width/2 - 1, y: 0)
        rightEdge.zPosition = 12
        addChild(rightEdge)

        // Inner highlight for glass effect
        let innerHighlight = SKSpriteNode(color: .white,
                                         size: CGSize(width: size.width - 8, height: size.height - 8))
        innerHighlight.alpha = 0.1
        innerHighlight.zPosition = 13
        addChild(innerHighlight)

        // Specular highlight (simulating light reflection)
        let specularHighlight = SKShapeNode(ellipseOf: CGSize(width: size.width * 0.6, height: size.height * 0.3))
        specularHighlight.fillColor = .white
        specularHighlight.strokeColor = .clear
        specularHighlight.position = CGPoint(x: -size.width * 0.15, y: size.height * 0.2)
        specularHighlight.alpha = 0.15
        specularHighlight.blendMode = .add
        specularHighlight.zPosition = 14
        addChild(specularHighlight)

        // Add subtle glow
        let glow = SKEffectNode()
        glow.shouldRasterize = true
        glow.filter = CIFilter(name: "CIGaussianBlur", parameters: ["inputRadius": 2.0])
        let glowSprite = SKSpriteNode(color: baseColor, size: CGSize(width: size.width + 4, height: size.height + 4))
        glowSprite.alpha = 0.3
        glow.addChild(glowSprite)
        glow.zPosition = 5
        addChild(glow)
    }

    private func createGradient() -> SKSpriteNode {
        let gradientNode = SKSpriteNode(color: .clear, size: size)

        // Create a subtle gradient effect using multiple layers
        for i in 0..<5 {
            let layer = SKSpriteNode(color: .black,
                                    size: CGSize(width: size.width, height: size.height / 5))
            layer.position = CGPoint(x: 0, y: -size.height/2 + CGFloat(i) * size.height/5 + size.height/10)
            layer.alpha = CGFloat(i) * 0.02
            gradientNode.addChild(layer)
        }

        return gradientNode
    }

    private func lightenColor(_ color: UIColor, by percentage: CGFloat) -> UIColor {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0

        color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)

        return UIColor(hue: hue,
                      saturation: max(0, saturation - percentage * 0.3),
                      brightness: min(1, brightness + percentage),
                      alpha: alpha)
    }

    private func darkenColor(_ color: UIColor, by percentage: CGFloat) -> UIColor {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0

        color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)

        return UIColor(hue: hue,
                      saturation: min(1, saturation + percentage * 0.2),
                      brightness: max(0, brightness - percentage),
                      alpha: alpha)
    }

    func addShimmerEffect() {
        // Add animated shimmer that reacts to "light"
        let shimmer = SKSpriteNode(color: .white, size: CGSize(width: 2, height: size.height))
        shimmer.alpha = 0
        shimmer.zPosition = 15
        shimmer.position = CGPoint(x: -size.width/2, y: 0)
        addChild(shimmer)

        let fadeIn = SKAction.fadeAlpha(to: 0.3, duration: 0.1)
        let moveAcross = SKAction.moveTo(x: size.width/2, duration: 0.3)
        let fadeOut = SKAction.fadeAlpha(to: 0, duration: 0.1)
        let reset = SKAction.moveTo(x: -size.width/2, duration: 0)
        let wait = SKAction.wait(forDuration: Double.random(in: 3...8))

        let sequence = SKAction.sequence([wait, fadeIn, moveAcross, fadeOut, reset])
        shimmer.run(SKAction.repeatForever(sequence))
    }
}