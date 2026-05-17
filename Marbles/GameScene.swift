//
//  GameScene.swift
//  Marbles
//
//  Created by Greg Delgado on 17/5/2026.
//

import SpriteKit
import CoreMotion

class Ball: SKSpriteNode {}

class GameScene: SKScene {
    var balls = ["ballBlue", "ballGreen", "ballPurple", "ballRed", "ballYellow"]
    var motionManager: CMMotionManager?
    let scoreLabel = SKLabelNode(fontNamed: "HelveticaNeue-Thin")
    var matchedBalls = Set<Ball>()

    var score = 0 {
        didSet {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            let scoreText = formatter.string(from: NSNumber(value: score)) ?? "0"
            scoreLabel.text = "SCORE: \(scoreText)"
        }
    }

    override func didMove(to view: SKView) {
        let background = SKSpriteNode(imageNamed: "checkerboard")
        background.position = CGPoint(x: frame.midX, y: frame.midY)
        background.zPosition = -1
        background.alpha = 0.2
        addChild(background)

        scoreLabel.fontSize = 72
        scoreLabel.position = CGPoint(x: 20, y: 20)
        scoreLabel.text = "SCORE: 0"
        scoreLabel.zPosition = 100
        scoreLabel.horizontalAlignmentMode = .left
        addChild(scoreLabel)

        let ballTextures: [String: SKTexture] = Dictionary(uniqueKeysWithValues:
            balls.map { name in
                let t = SKTexture(imageNamed: name)
                t.filteringMode = .nearest
                return (name, t)
            }
        )
        SKTexture.preload(Array(ballTextures.values)) {
            // Ready to create nodes without stutter
        }
        let ball = SKSpriteNode(imageNamed: "ballBlue")
        let ballRadius = ball.frame.width / 2.0

        for i in stride(from: ballRadius, to: view.bounds.width - ballRadius, by: ball.frame.width) {
            for j in stride(from: 100, to: view.bounds.height - ballRadius, by: ball.frame.height) {
                let ballType = balls.randomElement()!
                let ball = Ball(texture: ballTextures[ballType])
//                let ball = Ball(imageNamed: ballType)
                ball.position = CGPoint(x: i, y: j)
                ball.name = ballType

                ball.physicsBody = SKPhysicsBody(circleOfRadius: ballRadius)
                ball.physicsBody?.allowsRotation = false
                ball.physicsBody?.restitution = 0
                ball.physicsBody?.friction = 0

//                addChild(ball)
            }
        }

        let uniforms: [SKUniform] = [
            SKUniform(name: "u_speed", float: 1),
            SKUniform(name: "u_strength", float: 3),
            SKUniform(name: "u_frequency", float: 20)
        ]
        let shader = SKShader(fileNamed: "Background")
        shader.uniforms = uniforms
        background.shader = shader

        background.run(SKAction.repeatForever(SKAction.rotate(byAngle: .pi, duration: 10)))

        physicsBody = SKPhysicsBody(edgeLoopFrom: frame.inset(by: UIEdgeInsets(top: 100, left: 0, bottom: 0, right: 0)))
        motionManager = CMMotionManager()
        motionManager?.startAccelerometerUpdates()
    }
    
    override func update(_ currentTime: TimeInterval) {
        if let accelerometerData = motionManager?.accelerometerData {
            physicsWorld.gravity = CGVector(dx: accelerometerData.acceleration.y * -50, dy: accelerometerData.acceleration.x * 50)
        }
    }

//    func getMatches(from node: Ball) {
//        for body in node.physicsBody!.allContactedBodies() {
//            guard let ball = body.node as? Ball else { continue }
//            guard ball.name == node.name else { continue }
//            if !matchedBalls.contains(ball) {
//                matchedBalls.insert(ball)
//                getMatches(from: ball)
//            }
//        }
//    }

    func distance(from: Ball, to: Ball) -> CGFloat {
        return (from.position.x - to.position.x) * (from.position.x - to.position.x) + (from.position.y - to.position.y) * (from.position.y - to.position.y)
    }

    func getMatches(from startBall: Ball) {
        let matchWidth = startBall.frame.width * startBall.frame.width * 1.1

        for node in children {
            guard let ball = node as? Ball else { continue }
            guard ball.name == startBall.name else { continue }
            let dist = distance(from: startBall, to: ball)
            guard dist <= matchWidth else { continue }
            if !matchedBalls.contains(ball) {
                matchedBalls.insert(ball)
                getMatches(from: ball)
            }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard let position = touches.first?.location(in: self) else { return }
        guard let tappedBall = nodes(at: position).first(where: { $0 is Ball }) as? Ball else { return }

        matchedBalls.removeAll(keepingCapacity: true)
        getMatches(from: tappedBall)

        if matchedBalls.count > 3 {
            score += Int(pow(2, Double(min(matchedBalls.count, 16))))
            for ball in matchedBalls {
                if let particle = SKEmitterNode(fileNamed: "Explosion") {
                    particle.position = ball.position
                    addChild(particle)
                    let removeAfterDead = SKAction.sequence([SKAction.wait(forDuration: 3), SKAction.removeFromParent()])
                    particle.run(removeAfterDead)
                }
                ball.removeFromParent()
            }
        }

        if matchedBalls.count >= 5 {
            let omg = SKSpriteNode(imageNamed: "omg")
            omg.position = CGPoint(x: frame.midX, y: frame.midY)
            omg.zPosition = 100
            omg.xScale = 0.0001
            omg.yScale = 0.0001

            let appear = SKAction.group([
                SKAction.scale(to: 1.0, duration: 0.25),
                SKAction.fadeIn(withDuration: 0.25)
            ])
            let disappear = SKAction.group([
                SKAction.scale(to: 2.0, duration: 0.25),
                SKAction.fadeOut(withDuration: 0.25)
            ])
            let sequence = SKAction.sequence([
                appear,
                SKAction.wait(forDuration: 0.25),
                disappear
            ])
            addChild(omg)
            omg.run(sequence)
        }
    }
}
