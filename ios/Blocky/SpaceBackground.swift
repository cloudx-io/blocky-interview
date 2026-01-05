//
//  SpaceBackground.swift
//  JimsGame
//
//  Animated space background with stars and effects
//

import SpriteKit

extension SKTexture {
    convenience init(circleOfRadius radius: CGFloat) {
        let diameter = radius * 2
        UIGraphicsBeginImageContextWithOptions(CGSize(width: diameter, height: diameter), false, 0)
        let context = UIGraphicsGetCurrentContext()!

        context.setFillColor(UIColor.white.cgColor)
        context.fillEllipse(in: CGRect(x: 0, y: 0, width: diameter, height: diameter))

        let image = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()

        self.init(image: image)
    }
}

class SpaceBackground: SKNode {

    override init() {
        super.init()
        setupBackground()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupBackground() {
        // Create gradient background
        createGradientBackground()

        // Add distant stars
        createStarField()

        // Add twinkling stars
        createTwinklingStars()

        // Add moving nebula clouds
        createNebulaClouds()

        // Add occasional shooting stars
        startShootingStars()
    }

    private func createGradientBackground() {
        // Create a dark purple to black gradient effect using layers
        let colors: [(color: UIColor, position: CGFloat)] = [
            (UIColor(red: 0.05, green: 0.0, blue: 0.1, alpha: 1.0), 0.0),
            (UIColor(red: 0.1, green: 0.0, blue: 0.2, alpha: 1.0), 0.3),
            (UIColor(red: 0.02, green: 0.0, blue: 0.05, alpha: 1.0), 1.0)
        ]

        for i in 0..<20 {
            let progress = CGFloat(i) / 19.0
            let colorIndex = progress < 0.3 ? 0 : (progress < 0.7 ? 1 : 2)
            let layer = SKSpriteNode(color: colors[colorIndex].color,
                                    size: CGSize(width: 2000, height: 100))
            layer.position = CGPoint(x: 0, y: -500 + CGFloat(i) * 50)
            layer.zPosition = -1000
            layer.alpha = 0.5
            addChild(layer)
        }
    }

    private func createStarField() {
        // Create multiple layers of stars for depth
        for layer in 0..<3 {
            let starCount = 100 - (layer * 20)
            let baseSize = CGFloat(3 - layer)
            let brightness = 1.0 - CGFloat(layer) * 0.3

            for _ in 0..<starCount {
                let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.5...baseSize))
                star.fillColor = UIColor(white: brightness, alpha: CGFloat.random(in: 0.3...1.0))
                star.strokeColor = .clear
                star.position = CGPoint(
                    x: CGFloat.random(in: -1000...1000),
                    y: CGFloat.random(in: -800...800)
                )
                star.zPosition = CGFloat(-900 + layer * 10)

                // Add glow effect to some stars
                if Int.random(in: 0...10) > 7 {
                    star.glowWidth = CGFloat.random(in: 1...3)
                }

                addChild(star)
            }
        }
    }

    private func createTwinklingStars() {
        // Create special twinkling stars
        for _ in 0..<20 {
            let twinkleStar = SKSpriteNode(color: .white, size: CGSize(width: 2, height: 2))
            twinkleStar.position = CGPoint(
                x: CGFloat.random(in: -800...800),
                y: CGFloat.random(in: -600...600)
            )
            twinkleStar.zPosition = -850

            // Create twinkle animation
            let fadeIn = SKAction.fadeAlpha(to: 1.0, duration: Double.random(in: 0.5...2.0))
            let fadeOut = SKAction.fadeAlpha(to: 0.2, duration: Double.random(in: 0.5...2.0))
            let wait = SKAction.wait(forDuration: Double.random(in: 0.1...2.0))
            let twinkle = SKAction.sequence([fadeIn, fadeOut, wait])

            twinkleStar.run(SKAction.repeatForever(twinkle))
            addChild(twinkleStar)
        }
    }

    private func createNebulaClouds() {
        // Create subtle moving nebula clouds
        for _ in 0..<3 {
            let cloud = SKSpriteNode(color: UIColor(red: 0.5, green: 0.2, blue: 0.8, alpha: 0.05),
                                    size: CGSize(width: CGFloat.random(in: 200...400),
                                               height: CGFloat.random(in: 150...300)))
            cloud.position = CGPoint(
                x: CGFloat.random(in: -800...800),
                y: CGFloat.random(in: -600...600)
            )
            cloud.zPosition = -950
            cloud.blendMode = .add

            // Blur effect simulation with scaling
            let scaleUp = SKAction.scale(to: 1.2, duration: 20)
            let scaleDown = SKAction.scale(to: 0.8, duration: 20)
            let drift = SKAction.moveBy(x: CGFloat.random(in: -50...50),
                                       y: CGFloat.random(in: -30...30),
                                       duration: 40)
            let driftBack = drift.reversed()

            let cloudAnimation = SKAction.group([
                SKAction.sequence([scaleUp, scaleDown]),
                SKAction.sequence([drift, driftBack])
            ])

            cloud.run(SKAction.repeatForever(cloudAnimation))
            addChild(cloud)
        }
    }

    private func startShootingStars() {
        // Create shooting stars more frequently for more action
        let wait = SKAction.wait(forDuration: 3, withRange: 4)  // Much more frequent: every 3 seconds ± 2
        let createStar = SKAction.run { [weak self] in
            self?.createShootingStar()
        }
        let sequence = SKAction.sequence([wait, createStar])
        run(SKAction.repeatForever(sequence))

        // Also start with a few shooting stars immediately
        for _ in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0...2)) { [weak self] in
                self?.createShootingStar()
            }
        }
    }

    private func createShootingStar() {
        let shootingStar = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 30, height: 1))
        shootingStar.fillColor = .white
        shootingStar.strokeColor = .clear
        shootingStar.glowWidth = 2.0

        // Random starting position at edge of screen
        let startX = CGFloat.random(in: -500...500)
        let startY = 600
        shootingStar.position = CGPoint(x: startX, y: CGFloat(startY))
        shootingStar.zPosition = -800

        // Create trail effect without texture
        let trail = SKEmitterNode()
        trail.particleBirthRate = 100
        trail.particleLifetime = 0.5
        trail.particleScale = 0.1
        trail.particleScaleRange = 0.05
        trail.particleScaleSpeed = -0.2
        trail.particleColor = .white
        trail.particleColorBlendFactor = 1.0
        trail.particleAlpha = 0.8
        trail.particleAlphaSpeed = -2
        trail.particleSpeed = 30
        trail.particleSpeedRange = 10
        trail.emissionAngle = .pi
        trail.emissionAngleRange = .pi / 4
        trail.position = CGPoint(x: 15, y: 0)
        trail.zPosition = -801

        // Use a simple shape for particles
        let particleTexture = SKTexture(imageNamed: "")
        if particleTexture.size() == CGSize.zero {
            // Fallback: create a simple circle texture
            trail.particleTexture = SKTexture(circleOfRadius: 2)
        } else {
            trail.particleTexture = particleTexture
        }

        shootingStar.addChild(trail)
        addChild(shootingStar)

        // Animate shooting across screen
        let endX = startX + CGFloat.random(in: -800...800)
        let endY = CGFloat.random(in: -600 ... -300)

        let angle = atan2(endY - CGFloat(startY), endX - startX)
        shootingStar.zRotation = angle

        let distance = sqrt(pow(endX - startX, 2) + pow(endY - CGFloat(startY), 2))
        let duration = TimeInterval(distance / 200)  // Slower movement

        let move = SKAction.move(to: CGPoint(x: endX, y: endY), duration: duration)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let group = SKAction.group([move, SKAction.sequence([
            SKAction.wait(forDuration: duration - 0.3),
            fadeOut
        ])])

        shootingStar.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }

    func addPlanet(at position: CGPoint) {
        // Add a decorative planet
        let planet = SKShapeNode(circleOfRadius: CGFloat.random(in: 30...60))
        planet.fillColor = UIColor(
            hue: CGFloat.random(in: 0...1),
            saturation: 0.6,
            brightness: 0.7,
            alpha: 1.0
        )
        planet.strokeColor = planet.fillColor.withAlphaComponent(0.5)
        planet.lineWidth = 2
        planet.glowWidth = 5
        planet.position = position
        planet.zPosition = -890

        // Add slow rotation
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: Double.random(in: 60...120))
        planet.run(SKAction.repeatForever(rotate))

        addChild(planet)
    }
}