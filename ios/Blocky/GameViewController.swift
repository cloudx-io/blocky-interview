//
//  GameViewController.swift
//  Blocky
//
//  Created by Jim P on 9/23/25.
//

import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        if let view = self.view as! SKView? {
            // Create scene with view bounds for proper sizing on all devices
            let scene = GameScene(size: view.bounds.size)

            // Use .aspectFill to ensure scene fills the screen on all devices
            scene.scaleMode = .aspectFill

            // Present the scene
            view.presentScene(scene)

            view.ignoresSiblingOrder = true

            // Disable in production for better performance
            #if DEBUG
            view.showsFPS = true
            view.showsNodeCount = true
            #endif
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Handle device rotation and layout changes
        // Recreate scene with new bounds if size changed significantly
        if let view = self.view as? SKView,
           let currentScene = view.scene,
           abs(currentScene.size.width - view.bounds.size.width) > 50 ||
           abs(currentScene.size.height - view.bounds.size.height) > 50 {

            let newScene = GameScene(size: view.bounds.size)
            newScene.scaleMode = .aspectFill
            
            view.presentScene(newScene, transition: SKTransition.fade(withDuration: 0.3))
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .phone {
            return .allButUpsideDown
        } else {
            return .all
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}

